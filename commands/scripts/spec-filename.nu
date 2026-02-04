#!/usr/bin/env nu

# Generate next available spec filename

def main [] {
    let specs_dir = "specs"
    let date = (date now | format date "%Y-%m-%d")

    # Create specs directory if missing
    if not ($specs_dir | path exists) {
        mkdir $specs_dir
    }

    # Find next sequence number
    let pattern = $"($date)-interview-*.md"
    let existing = (glob $"($specs_dir)/($pattern)" | sort)

    let next_num = if ($existing | is-empty) {
        1
    } else {
        # Extract highest number and increment
        let last = ($existing | last | path basename)
        let num_str = ($last | parse "{date}-interview-{num}.md" | get num.0)
        ($num_str | into int) + 1
    }

    # Output path with zero-padded number
    print $"($specs_dir)/($date)-interview-($next_num | fill -a right -c '0' -w 3).md"
}
