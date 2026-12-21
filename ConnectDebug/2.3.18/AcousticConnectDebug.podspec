
Pod::Spec.new do |s|
  s.name = 'AcousticConnectDebug'
  s.version = '2.3.18'
  s.author = 'Acoustic, L.P.'
  s.license = { :type => 'Proprietary, Acoustic, L.P.', :text => 'https://github.com/go-acoustic/Connect/blob/master/Licenses/License' }
  s.homepage = 'https://github.com/go-acoustic/Connect'
  s.summary = 'Acoustic Connect iOS SDK. Install with SPM (go-acoustic/Connect-SP) or CocoaPods via go-acoustic/PodSpecs.'
  s.description = <<-DESC
Acoustic Connect iOS SDK.

Swift Package Manager is the recommended integration:
https://github.com/go-acoustic/Connect-SP (release) or https://github.com/go-acoustic/ConnectDebug-SP (debug).

For CocoaPods, add the Acoustic spec repo above the CocoaPods CDN in your Podfile:
  source 'https://github.com/go-acoustic/PodSpecs.git'
  source 'https://cdn.cocoapods.org/'

CocoaPods trunk becomes read-only on 2 December 2026 and receives no later versions of this pod.
  DESC
  s.cocoapods_version = '>= 1.10.0'
  s.platforms = { :ios => '15.1' }
  s.source = { :git => 'https://github.com/go-acoustic/Connect.git', :tag => '2.3.18'}
  s.default_subspecs = 'Core', 'Push', 'PushExtensions', 'Umbrella'
  s.subspec 'Core' do |core|
    core.frameworks = 'SystemConfiguration', 'CoreTelephony', 'CoreLocation', 'WebKit'
    core.library = 'z'
    core.resource = "SDKs/iOS/Debug/ConnectResources.bundle"
    core.vendored_frameworks = 'SDKs/iOS/Debug/ConnectCore.xcframework', 'SDKs/iOS/Debug/Tealeaf.xcframework', 'SDKs/iOS/Debug/EOCore.xcframework'
    core.preserve_paths = 'SDKs/iOS/Debug/*.xcframework/**/dSYMs/*'
  end
  s.subspec 'PushExtensions' do |ext|
    ext.frameworks = 'UserNotifications', 'UserNotificationsUI'
    ext.vendored_frameworks = 'SDKs/iOS/Debug/ConnectPushExtensions.xcframework'
  end
  s.subspec 'Push' do |push|
    push.dependency 'AcousticConnectDebug/Core'
    push.dependency 'AcousticConnectDebug/PushExtensions'
    push.frameworks = 'UserNotifications'
    push.vendored_frameworks = 'SDKs/iOS/Debug/ConnectPush.xcframework'
  end
  s.subspec 'Umbrella' do |umbrella|
    umbrella.dependency 'AcousticConnectDebug/Core'
    umbrella.dependency 'AcousticConnectDebug/Push'
    umbrella.dependency 'AcousticConnectDebug/PushExtensions'
    umbrella.xcconfig = { 'HEADER_SEARCH_PATHS' => '"$(PODS_ROOT)/SDKs/iOS/Debug/Connect.xcframework/*/Connect.framework/Headers/"/** ' }
    umbrella.vendored_frameworks = 'SDKs/iOS/Debug/Connect.xcframework'
    umbrella.script_phase = {
      :name => 'Copy AcousticConnectDebug dSYMs',
      :execution_position => :after_compile,
      :input_files => ['$(PODS_ROOT)/AcousticConnectDebug/SDKs/iOS/Debug/ConnectCore.xcframework/Info.plist', '$(PODS_ROOT)/AcousticConnectDebug/SDKs/iOS/Debug/Tealeaf.xcframework/Info.plist', '$(PODS_ROOT)/AcousticConnectDebug/SDKs/iOS/Debug/EOCore.xcframework/Info.plist', '$(PODS_ROOT)/AcousticConnectDebug/SDKs/iOS/Debug/ConnectPush.xcframework/Info.plist', '$(PODS_ROOT)/AcousticConnectDebug/SDKs/iOS/Debug/ConnectPushExtensions.xcframework/Info.plist'],
      :output_files => ['$(DWARF_DSYM_FOLDER_PATH)/ConnectCore.framework.dSYM/Contents/Info.plist', '$(DWARF_DSYM_FOLDER_PATH)/Tealeaf.framework.dSYM/Contents/Info.plist', '$(DWARF_DSYM_FOLDER_PATH)/EOCore.framework.dSYM/Contents/Info.plist', '$(DWARF_DSYM_FOLDER_PATH)/ConnectPush.framework.dSYM/Contents/Info.plist', '$(DWARF_DSYM_FOLDER_PATH)/ConnectPushExtensions.framework.dSYM/Contents/Info.plist'],
      :script => <<-'SCRIPT'
[ "$PLATFORM_NAME" = iphoneos ] || exit 0
for n in ConnectCore Tealeaf EOCore ConnectPush ConnectPushExtensions; do
  for d in "$PODS_ROOT/AcousticConnectDebug/SDKs/iOS/Debug/$n.xcframework"/ios-*/dSYMs/"$n.framework.dSYM"; do
    case "$d" in *-simulator/dSYMs/*) continue ;; esac
    [ -d "$d" ] || continue
    mkdir -p "$DWARF_DSYM_FOLDER_PATH/$n.framework.dSYM" || exit 1
    rsync -a --delete "$d/" "$DWARF_DSYM_FOLDER_PATH/$n.framework.dSYM/" || exit 1
  done
done
SCRIPT
    }
  end
end