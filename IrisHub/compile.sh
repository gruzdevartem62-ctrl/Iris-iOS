#!/bin/bash
set -euo pipefail
case "$1" in
LiveContainer)
  xcodebuild archive -archivePath "$RUNNER_TEMP/Hub" -scheme LiveContainer -project LiveContainer.xcodeproj -sdk iphoneos -arch arm64 -configuration Release CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO > "$RUNNER_TEMP/hub.log" 2>&1 || { grep -Ei 'error:|failed|not found' "$RUNNER_TEMP/hub.log" | tail -55; tail -15 "$RUNNER_TEMP/hub.log"; exit 1; }
  mkdir Payload
  cp -R "$RUNNER_TEMP/Hub.xcarchive/Products/Applications/LiveContainer.app" Payload/
  if [ -d Payload/LiveContainer.app/Frameworks/SideStoreSupport.framework ]; then
    mv Payload/LiveContainer.app/Frameworks/SideStoreSupport.framework "$RUNNER_TEMP/"
  fi
  zip -qry ../IrisHub-LiveContainer.ipa Payload
  ;;
Swiftgram)
  python3 - <<'PY'
from pathlib import Path
import subprocess,re
sdk=subprocess.check_output(['xcrun','--sdk','iphoneos','--show-sdk-version'],text=True)
if tuple(map(int,sdk.strip().split('.')[:2])) < (27,1):
    for name in ['ReservedArea.swift','WindowContent.swift']:
        p=Path('submodules/Display/Source')/name
        s,n=re.subn(r'if #available\(iOS 27\.1, \*\) \{\s*return [^\n]*reservedRegions[^\n]*\s*\}', '// Region API unavailable with this SDK', p.read_text())
        assert n==1
        p.write_text(s)
    p=Path('submodules/TelegramUI/Components/ShareScreen/BUILD')
    p.write_text(p.read_text().replace('"-warnings-as-errors",','"-Onone",',1))
p=Path('build-system/bazel-rules/rules_apple/apple/internal/rule_support.bzl')
s=p.read_text()
assert 'requires_signing_for_device = True,' in s
s=s.replace('requires_signing_for_device = True,','requires_signing_for_device = False,')
s=s.replace('codesigning_exceptions = _CODESIGNING_EXCEPTIONS.none,','codesigning_exceptions = _CODESIGNING_EXCEPTIONS.sign_with_provisioning_profile,')
p.write_text(s)
p=p.parent/'partials/provisioning_profile.bzl'
s=p.read_text()
i=s.index('    if not profile_artifact:')
j=s.index('    # Create intermediate file',i)
p.write_text(s[:i]+'    if not profile_artifact:\n        return struct(bundle_files = [])\n\n'+s[j:])
PY
  python3 -u build-system/Make/Make.py --overrideXcodeVersion --bazelUserRoot="$RUNNER_TEMP/bazel" build --configurationPath=iris.json --codesigningInformationPath=build-system/fake-codesigning --configuration=release_arm64 --disableProvisioningProfiles --buildNumber="$((110000 + GITHUB_RUN_NUMBER))" --outputBuildArtifactsPath="$RUNNER_TEMP/out"
  cp "$RUNNER_TEMP/out/Swiftgram.ipa" ../IrisHub-Swiftgram.ipa
  ;;
*) exit 2 ;;
esac
unzip -tq "../IrisHub-$1.ipa"
