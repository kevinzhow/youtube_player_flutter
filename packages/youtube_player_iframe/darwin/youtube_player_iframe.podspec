Pod::Spec.new do |s|
  s.name             = 'youtube_player_iframe'
  s.version          = '6.0.2'
  s.summary          = 'Native timed-text observation for youtube_player_iframe.'
  s.description      = <<-DESC
Timed-text resource observation for the WebView used by youtube_player_iframe.
                       DESC
  s.homepage         = 'https://github.com/sarbagyastha/youtube_player_flutter'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Sarbagya Dhaubanjar' => 'sarbagyastha@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'youtube_player_iframe/Sources/youtube_player_iframe/**/*.swift'
  s.ios.dependency 'Flutter'
  s.osx.dependency 'FlutterMacOS'
  s.ios.deployment_target = '13.0'
  s.osx.deployment_target = '10.15'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386'
  }
  s.swift_version = '5.0'
end
