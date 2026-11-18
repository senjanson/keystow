# Flutter 的 Gradle 插件在 release 构建里默认开启 R8，并自动带上这个文件。

# SQLCipher：native 代码按类名、方法名回调 Java 层，被混淆或删掉后自动填充打开数据库会崩
-keep class net.zetetic.database.** { *; }
-keepclassmembers class net.zetetic.database.** { native <methods>; }

# security-crypto 依赖的 Tink 引用了编译期注解，运行时不需要
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**

# uCrop 2.2.11 只在裁剪网络图片时用 OkHttp（compileOnly，不打进包里）。我们只裁本地文件
-dontwarn okhttp3.**
