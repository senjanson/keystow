Pod::Spec.new do |s|
  s.name             = 'lan_discovery'
  s.version          = '0.0.1'
  s.summary          = 'Bonjour discovery for Keystow'
  s.homepage         = 'https://example.invalid'
  s.license          = { :type => 'Proprietary' }
  s.author           = 'Keystow'
  s.source           = { :path => '.' }
  s.source_files     = 'lan_discovery/Sources/lan_discovery/**/*.swift'
  s.ios.dependency 'Flutter'
  s.osx.dependency 'FlutterMacOS'
  s.ios.deployment_target = '15.5'
  s.osx.deployment_target = '12.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
