#!/usr/bin/env nu

# Sync script to pull directories and files from multiple git repositories

# Main entry point
def main [] {
    let base_dir = ($env.FILE_PWD | path dirname)

    # ============================================================================
    # CONFIGURATION - Define repositories and items to sync
    # ============================================================================
    let repos = [
        {
            url: "git@github.com:glittercowboy/taches-cc-resources.git"
            directories: [
                "skills/create-agent-skills"
                "skills/create-slash-commands"
                "skills/create-subagents"
            ]
            files: [
                "commands/audit-skill.md"
                "commands/audit-slash-command.md"
                "commands/create-agent-skill.md"
                "commands/create-slash-command.md"
                "commands/create-subagent.md"
                "commands/heal-skill.md"
            ]
        }
        # Add more repositories here:
        # {
        #     url: "git@github.com:example/another-repo.git"
        #     directories: [
        #         "path/to/dir"
        #     ]
        #     files: [
        #         "path/to/file.md"
        #     ]
        # }
    ]
    # ============================================================================

    for repo in $repos {
        sync-repo $repo $base_dir
    }

    print $"\n(ansi green_bold)All syncs complete!(ansi reset)\n"
}

# Sync all items from a single repository
def sync-repo [repo: record, base_dir: string] {
    print-repo-header $repo.url

    let temp_dir = (clone-repo $repo.url)

    if ($temp_dir | is-empty) {
        return
    }

    # Sync directories
    if ($repo.directories | length) > 0 {
        print $"\n(ansi cyan_bold)Syncing directories...(ansi reset)"
        for dir in $repo.directories {
            sync-directory $temp_dir $base_dir $dir
        }
    }

    # Sync files
    if ($repo.files | length) > 0 {
        print $"\n(ansi cyan_bold)Syncing files...(ansi reset)"
        for file in $repo.files {
            sync-file $temp_dir $base_dir $file
        }
    }

    # Cleanup
    print $"\n(ansi dark_gray)Cleaning up temp directory...(ansi reset)"
    rm -rf $temp_dir
}

# Print a formatted header for a repository
def print-repo-header [url: string] {
    print $"\n(ansi magenta_bold)════════════════════════════════════════════════════════════════(ansi reset)"
    print $"(ansi magenta_bold)Repository:(ansi reset) (ansi cyan)($url)(ansi reset)"
    print $"(ansi magenta_bold)════════════════════════════════════════════════════════════════(ansi reset)"
}

# Clone a repository to a temporary directory
# Returns the temp directory path, or empty string on failure
def clone-repo [url: string]: nothing -> string {
    let temp_dir = (mktemp -d)
    print $"Cloning to: (ansi dark_gray)($temp_dir)(ansi reset)"

    git clone --depth 1 $url $temp_dir

    if ($env.LAST_EXIT_CODE? | default 0) != 0 {
        print $"(ansi red_bold)Error:(ansi reset) Failed to clone repository"
        rm -rf $temp_dir
        return ""
    }

    $temp_dir
}

# Sync a single directory from source to destination
def sync-directory [temp_dir: string, base_dir: string, dir: string] {
    let src = ($temp_dir | path join $dir)
    let dest = ($base_dir | path join $dir)
    let dest_parent = ($dest | path dirname)

    if ($src | path exists) {
        mkdir $dest_parent

        if ($dest | path exists) {
            rm -rf $dest
        }

        cp -r $src $dest
        print $"  (ansi green_bold)✓(ansi reset) Synced directory: (ansi cyan)($dir)(ansi reset)"
    } else {
        print $"  (ansi red_bold)✗(ansi reset) Directory not found in source: (ansi yellow)($dir)(ansi reset)"
    }
}

# Sync a single file from source to destination
def sync-file [temp_dir: string, base_dir: string, file: string] {
    let src = ($temp_dir | path join $file)
    let dest = ($base_dir | path join $file)
    let dest_parent = ($dest | path dirname)

    if ($src | path exists) {
        mkdir $dest_parent
        cp $src $dest
        print $"  (ansi green_bold)✓(ansi reset) Synced file: (ansi cyan)($file)(ansi reset)"
    } else {
        print $"  (ansi red_bold)✗(ansi reset) File not found in source: (ansi yellow)($file)(ansi reset)"
    }
}
