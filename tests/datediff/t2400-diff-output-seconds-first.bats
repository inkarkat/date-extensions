#!/usr/bin/env bats

load fixture

readonly INPUT_DATE='1976-10-20'

@test "diff and addendum with output formats and --output-seconds-first" {
    typeset -A data=(
	[seconds]='-1562058000'
	[minutes]='-26034300'
	[hours]='-433905'
	[days]='-18079'
	[weeks]='-2583'
	[months]='-602'
	[years]='-49'
	[generations]='-2'
	[original]="$INPUT_DATE"
	[epoch]='@214614000'
	[whole-units]='2583 weeks = 602.6 months = 49.5 years = 2 generations ago'
	[smallest-unit]='2583 weeks ago'
	[best-unit]='2 generations ago'
	[largest-unit]='2 generations ago'
	[precise]='1g 19y 6mo 4d 14h 24m ago'
	[textform]='[2583 weeks ago|602.6 months ago|49.5 years ago|2 generations ago|1g 19y 6mo 4d 14h 24m ago|2583 weeks = 602.6 months = 49.5 years = 2 generations ago]'
    )

    for outputFormat in "${!data[@]}"
    do
	run -0 datediff --output "$outputFormat" --output-seconds-first --file - <<<"$INPUT_DATE"$'\twith\ttext' \
	    && assert_output "-1562058000	${data["$outputFormat"]}"$'\twith\ttext' \
	    || fail "$ --output $outputFormat --output-seconds-first"

	run -0 datediff --prefix '(' --suffix ')' --output "$outputFormat" --output-seconds-first --file - <<<"$INPUT_DATE"$'\twith\ttext' \
	    && assert_output "-1562058000	(${data["$outputFormat"]})"$'\twith\ttext' \
	    || fail "--prefix '(' --suffix ')' --output $outputFormat --output-seconds-first"
    done
}

@test "only print seconds and addendum with output format empty and --output-seconds-first" {
    run -0 datediff --output empty --output-seconds-first --file - <<<"$INPUT_DATE"$'\twith\ttext'
    assert_output $'-1562058000\twith\ttext'

    run -0 datediff --prefix '(' --suffix ')' --output empty --output-seconds-first --file - <<<"$INPUT_DATE"$'\twith\ttext'
    assert_output $'-1562058000\t()with\ttext'
}

@test "print seconds twice via --output-seconds-first" {
    run -0 datediff --output seconds --output-seconds-first "$INPUT_DATE"
    assert_output $'-1562058000\t-1562058000'
}

@test "print default output format and --output-seconds-first" {
    run -0 datediff --output-seconds-first "$INPUT_DATE"
    assert_output $'-1562058000\t2583 weeks = 602.6 months = 49.5 years = 2 generations = 1g 19y 6mo 4d 14h 24m ago'
}

@test "print seconds and hours via --output-seconds-first with custom field separator" {
    run -0 datediff --field-separator ' : ' --output hours --output-seconds-first "$INPUT_DATE"
    assert_output '-1562058000 : -433905'
}

@test "print seconds and hours via --output-seconds-first and output flags" {
    for outputFlag in --output-positive --output-inverted --absolute
    do
	run -0 datediff --output hours $outputFlag --output-seconds-first "$INPUT_DATE" \
	    && assert_output $'1562058000\t433905' \
	    || fail "$outputFlag"
    done
}
