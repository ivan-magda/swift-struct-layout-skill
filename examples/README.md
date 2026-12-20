# Running the Swift layout probe

Run the [probe](layout-probe.swift) with a Swift 6 toolchain from the root of a checkout of this repository. The probe reports only the standalone declarations on the machine where you run it.

```sh
(
probe_dir=$(mktemp -d "${TMPDIR:-/tmp}/swift-layout-probe.XXXXXX") || exit 1
trap 'rm -f "$probe_dir/layout-probe"; rmdir "$probe_dir"' EXIT

swiftc --version
swiftc -print-target-info
uname -a
printf '%s\n' 'language mode: 6; optimization: -O; SDK/target: compiler defaults'
swiftc -swift-version 6 -O examples/layout-probe.swift -o "$probe_dir/layout-probe" &&
  "$probe_dir/layout-probe"
)
```

The subshell keeps `probe_dir`, the exit trap, and any `exit` local to this sequence; cleanup runs when it finishes. The temporary executable uses the native compiler defaults; record any SDK or target overrides if you adapt the command. The example declares its own internal types in one module, without library evolution. Cleanup removes only the executable and temporary directory created here. Keep project build caches for repeated real-type probes. Results from this example describe these declarations on the executing target, not the original types in another project or another target.

## Checking the model

For the [layout model](../plugin/skills/swift-struct-layout-skill/references/layout.md), compare the measured field offsets with the following calculation. Use the stored field sizes and alignments from the target build.

```text
cursor = 0; A = 1
for each actual stored instance field in candidate order:
    offset = roundUp(cursor, field.alignment)
    cursor = offset + field.size
    A = max(A, field.alignment)
size = cursor
alignment = A
stride = max(1, roundUp(size, A))
```

See Apple’s [offset API](https://developer.apple.com/documentation/swift/memorylayout/offset(of:)) for the limits of field offset measurements.
