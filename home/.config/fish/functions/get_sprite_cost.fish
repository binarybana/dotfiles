function get_sprite_cost
    set -l cgroup_dir /sys/fs/cgroup

    # Verify cgroup v2 files are accessible
    if not test -f "$cgroup_dir/cpu.stat"; or not test -f "$cgroup_dir/memory.current"
        echo "Error: cgroup v2 files not found at $cgroup_dir" >&2
        return 1
    end

    # 1. Extract cumulative CPU usage (microseconds)
    set -l cpu_match (string match -r '^usage_usec\s+(\d+)' < $cgroup_dir/cpu.stat)
    set -l cpu_usec $cpu_match[2]

    # 2. Extract current memory usage (bytes)
    set -l mem_bytes (cat $cgroup_dir/memory.current)

    # 3. Calculate sprite runtime (seconds) using PID 1 epoch
    set -l start_time (stat -c %Y /proc/1)
    set -l current_time (date +%s)
    set -l runtime (math "$current_time - $start_time")

    if test $runtime -lt 1
        set -l runtime 1
    end

    # Pricing constants (from billing UI)
    set -l cpu_rate 0.07 # USD per CPU-hour
    set -l mem_rate 0.04375 # USD per GB-hour
    set -l mem_floor_gb 0.25 # 250 MB floor per second

    # Compute CPU metrics
    set -l cpu_hours (math "$cpu_usec / 3600000000")
    set -l cpu_cost (math "$cpu_hours * $cpu_rate")

    # Compute Memory metrics (using SI decimal units matching the 250MB = 0.25GB UI definition)
    set -l current_mem_gb (math "$mem_bytes / 1000000000")
    set -l billed_mem_gb $current_mem_gb
    set -l floor_active No

    # Native float comparison using Fish's built-in test
    if test "$current_mem_gb" -lt "$mem_floor_gb"
        set billed_mem_gb $mem_floor_gb
        set floor_active "Yes (0.25 GB floor applied)"
    end

    set -l mem_hours (math "$runtime / 3600")
    set -l mem_cost (math "$billed_mem_gb * $mem_hours * $mem_rate")

    # Totals
    set -l total_cost (math "$cpu_cost + $mem_cost")

    # Output formatting
    printf "Sprite Resource & Cost Metrics\n"
    printf "========================================\n"
    printf "Runtime:         %.0f seconds (%.4f hours)\n" $runtime (math "$runtime / 3600")
    printf "CPU Core-Hours:  %.6f hours\n" $cpu_hours
    printf "Current Memory:  %.4f GB\n" $current_mem_gb
    printf "Memory Floor:    %s\n" $floor_active
    printf "----------------------------------------\n"
    printf "CPU Cost:        \$%.6f\n" $cpu_cost
    printf "Memory Cost*:    \$%.6f\n" $mem_cost
    printf "Estimated Total: \$%.6f\n" $total_cost
    printf "========================================\n"
    printf "*Note: Memory cost assumes current footprint is representative of the historical run.\n"
end
