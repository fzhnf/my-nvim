#!/usr/bin/env fish
#MISE description="mise use -g the tools declared on line 1 of ftplugins"

set files $argv
if test (count $files) -eq 0
    set files ~/.config/nvim/ftplugin/*.lua
end

set tools
for f in $files
    set -l first (head -n1 -- $f)
    set -l match (string match -rg -- '^--\s*mise:\s*(.+)$' $first)
    test -z "$match"; and continue

    # Drop annotations like "(optional)" / "(rustup)", then split on commas/space.
    set -l cleaned (string replace -ar -- '\s*\([^)]*\)' '' $match)
    set cleaned (string replace -ar -- '[\s,]+' ' ' $cleaned)
    set tools $tools (string split -n ' ' -- $cleaned)
end

if test (count $tools) -eq 0
    echo "No '-- mise:' tools found" >&2
    exit 1
end

set -l failed
for tool in $tools
    test -z "$tool"; and continue
    echo "mise use -g $tool"
    if not mise use -g $tool
        set failed $failed $tool
    end
end

if test (count $failed) -gt 0
    echo "Failed to install (not available via mise?): $failed" >&2
    exit 1
end
