if type --query aws_completer
    function __awsr_completer
        set --local --export COMP_LINE \
            (commandline --current-process --cut-at-cursor)

        set --local --export COMP_POINT \
            (string length -- $COMP_LINE)

        aws_completer | tr -d ' '
    end

    complete --command awsr --no-files --arguments '(__awsr_completer)'
end
