package com.asen.lan_discovery

import android.content.Context
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** 用系统的 NSD 广播和查找设备。连接由 Dart 的 Socket 建立，这里不碰数据。 */
class LanDiscoveryPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var nsd: NsdManager
    private val main = Handler(Looper.getMainLooper())

    private var registration: NsdManager.RegistrationListener? = null
    private var discovery: NsdManager.DiscoveryListener? = null

    /** 系统同一时间只能解析一个服务，多了直接失败，要排队 */
    private val queue = ArrayDeque<NsdServiceInfo>()
    private var resolving = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        nsd = binding.applicationContext.getSystemService(Context.NSD_SERVICE) as NsdManager
        channel = MethodChannel(binding.binaryMessenger, "com.asen.password/lan_discovery")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        stopAdvertising()
        stopBrowsing()
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "advertise" -> {
                stopAdvertising()
                val info = NsdServiceInfo().apply {
                    serviceName = call.argument<String>("name")
                    serviceType = call.argument<String>("type")
                    port = call.argument<Int>("port")!!
                    call.argument<Map<String, String>>("txt")?.forEach { (k, v) -> setAttribute(k, v) }
                }
                val listener = Registration()
                registration = listener
                nsd.registerService(info, NsdManager.PROTOCOL_DNS_SD, listener)
                result.success(null)
            }
            "stopAdvertising" -> {
                stopAdvertising()
                result.success(null)
            }
            "browse" -> {
                stopBrowsing()
                val listener = Discovery()
                discovery = listener
                nsd.discoverServices(
                    call.argument<String>("type")!!, NsdManager.PROTOCOL_DNS_SD, listener,
                )
                result.success(null)
            }
            "stopBrowsing" -> {
                stopBrowsing()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun stopAdvertising() {
        registration?.let { runCatching { nsd.unregisterService(it) } }
        registration = null
    }

    private fun stopBrowsing() {
        discovery?.let { runCatching { nsd.stopServiceDiscovery(it) } }
        discovery = null
        queue.clear()
    }

    private fun send(method: String, args: Map<String, Any?>) {
        main.post { channel.invokeMethod(method, args) }
    }

    private inner class Registration : NsdManager.RegistrationListener {
        override fun onServiceRegistered(info: NsdServiceInfo) =
            send("advertised", mapOf("name" to info.serviceName))

        override fun onRegistrationFailed(info: NsdServiceInfo, code: Int) =
            send("advertiseFailed", mapOf("code" to code))

        override fun onServiceUnregistered(info: NsdServiceInfo) {}
        override fun onUnregistrationFailed(info: NsdServiceInfo, code: Int) {}
    }

    private inner class Discovery : NsdManager.DiscoveryListener {
        override fun onStartDiscoveryFailed(type: String, code: Int) =
            send("browseFailed", mapOf("code" to code))

        override fun onServiceFound(info: NsdServiceInfo) {
            main.post {
                // 同一网络里谁都能广播，不能无限排队
                if (discovery !== this || queue.size >= 64) return@post
                queue.addLast(info)
                resolveNext()
            }
        }

        override fun onServiceLost(info: NsdServiceInfo) {
            main.post { queue.removeAll { it.serviceName == info.serviceName } }
            send("lost", mapOf("name" to info.serviceName))
        }

        override fun onStopDiscoveryFailed(type: String, code: Int) {}
        override fun onDiscoveryStarted(type: String) {}
        override fun onDiscoveryStopped(type: String) {}
    }

    /** 只在主线程调用 */
    private fun resolveNext() {
        if (resolving) return
        val info = queue.removeFirstOrNull() ?: return
        resolving = true
        @Suppress("DEPRECATION")
        nsd.resolveService(info, object : NsdManager.ResolveListener {
            override fun onServiceResolved(resolved: NsdServiceInfo) {
                @Suppress("DEPRECATION")
                val hosts = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                    resolved.hostAddresses
                } else {
                    listOfNotNull(resolved.host)
                }
                send(
                    "found",
                    mapOf(
                        "name" to resolved.serviceName,
                        "port" to resolved.port,
                        "addresses" to hosts.mapNotNull { it.hostAddress },
                        "txt" to resolved.attributes.mapValues { (_, v) ->
                            v?.toString(Charsets.UTF_8) ?: ""
                        },
                    ),
                )
                done()
            }

            override fun onResolveFailed(failed: NsdServiceInfo, code: Int) = done()

            private fun done() {
                main.post {
                    resolving = false
                    resolveNext()
                }
            }
        })
    }
}
