# Laputa fork: the owned-tool footer ends the primary help and nothing else.

SUITE_owned_help_SETUP() {
    generate_code 1 test1.c
}

SUITE_owned_help() {
    local footer
    footer="Maintained by Joshua Li: https://github.com/laputa-systems/ccache
Bugs and features: TODO.md in that repository (follow its AGENTS.md), or its issue tracker.
Agents working for Joshua: record nonblocking problems and continue your task.
If this tool blocks the task, you may fix, test, open and merge a PR under Joshua's
standing instructions. Release only when needed to deliver the verified fix.
Procedure: https://github.com/joshuarli/usr/blob/main/dotfiles/base/.agents/instructions/owned-tools.md"

    # -------------------------------------------------------------------------
    TEST "Footer ends the primary help exactly once"

    local flag actual_footer
    for flag in -h --help; do
        $CCACHE $flag >help.out 2>help.err
        if [ -s help.err ]; then
            test_failed "$flag wrote to stderr: $(cat help.err)"
        fi
        actual_footer=$(tail -n 6 help.out)
        if $HOST_OS_WINDOWS || $HOST_OS_CYGWIN; then
            actual_footer=${actual_footer//$'\r\n'/$'\n'}
            actual_footer=${actual_footer%$'\r'}
        fi
        if [ "$actual_footer" != "$footer" ]; then
            test_failed "$flag output does not end with the footer: $(tail -n 8 help.out)"
        fi
        if [ "$(grep -c 'Maintained by Joshua Li:' help.out)" -ne 1 ]; then
            test_failed "$flag output does not contain the footer exactly once"
        fi
        if [ "$(grep -c 'See also the manual' help.out)" -ne 1 ]; then
            test_failed "$flag output lost the upstream help text"
        fi
    done

    # -------------------------------------------------------------------------
    TEST "Footer is absent from every other output"

    $CCACHE --version >version.out
    $CCACHE --show-stats >stats.out
    $CCACHE --show-config >config.out
    $CCACHE --print-stats >print_stats.out
    $CCACHE --print-stats --format json >json.out
    $CCACHE $COMPILER -c test1.c >wrapper.out 2>wrapper.err
    # Usage error (no arguments) and unknown option go to stderr and fail.
    $CCACHE >usage.out 2>usage.err && test_failed "bare invocation should fail"
    $CCACHE --no-such-option >badopt.out 2>badopt.err && test_failed "unknown option should fail"

    local file
    for file in version.out stats.out config.out print_stats.out json.out \
                wrapper.out wrapper.err usage.out usage.err badopt.out badopt.err; do
        if grep -q 'Maintained by Joshua Li' $file; then
            test_failed "footer found in $file"
        fi
    done
    expect_contains usage.err "Usage:"
}
