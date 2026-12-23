#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint rapier_physics.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'rapier_physics'
  s.version          = '0.7.0'
  s.summary          = 'Rapier Physics plugin project.'
  s.description      = <<-DESC
A Rapier Physics plugin project.
                       DESC
  s.homepage         = 'https://github.com/macbearchen/rapier_physics'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'macbearchen' => 'https://github.com/macbearchen' }

  s.source           = { :path => '.' }
  s.source_files = 'rapier_physics/Sources/rapier_physics/**/*'

  # If your plugin requires a privacy manifest, for example if it collects user
  # data, update the PrivacyInfo.xcprivacy file to describe your plugin's
  # privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  s.resource_bundles = {'rapier_physics_privacy' => ['rapier_physics/Sources/rapier_physics/PrivacyInfo.xcprivacy']}

  s.dependency 'FlutterMacOS'

  s.platform = :osx, '10.15'
  s.swift_version = '5.0'

  s.vendored_frameworks = 'rapier_physics/rapier_ffi.xcframework'
  s.static_framework = true

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'OTHER_LDFLAGS' => '-all_load'
  }

  s.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '-all_load'
  }
end
