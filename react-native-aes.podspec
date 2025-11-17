
Pod::Spec.new do |s|
  s.name          = 'react-native-aes'
  s.version       = '0.0.1'
  s.summary       = 'Native module for AES encryption'
  s.author        = "ably"
  s.license       = 'MIT'
  s.requires_arc  = true
  s.homepage      = "https://github.com/ably-forks/react-native-aes"
  s.source        = { :git => 'https://github.com/ably-forks/react-native-aes', :tag => "v#{s.version}" }
  s.platforms     = { :ios => "9.0", :visionos => "1.0" }
  s.source_files  = "ios/**/*.{h,m}"

  s.dependency "React-Core"
end
