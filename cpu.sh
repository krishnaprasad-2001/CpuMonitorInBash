BAR_LENGTH=30

EMPTY_CHAR=' '

if [[ -n $NO_COLOR ]]
then
    COLOR1=
    COLOR2=
    COLOR3=
    DIM=
    RST=
else
    BAR_CHAR=$'\e[33m|\e[0m'
    COLOR1=$'\e[31m'
    COLOR2=$'\e[35m'
    COLOR3=$'\e[36m'
    DIM=$'\e[2m'
    RST=$'\e[0m'
fi


# copy the data from the current array to the previous array
copy-data(){
    previous=() 
    local key value 
    for key in ${!current[@]};
    do
        value=${current[$key]}
        previous[$key]=$value
    done
}

read-proc(){
    local key user nice system idle iowait
    local irq softirq steal guest guest_nice  
    local busy num
    local value
    while read -r key user nice system idle iowait \
        irq softirq steal guest guest_nice 
    do
        if [[ $key != cpu* ]]
        then
            continue
        elif [[ $key == 'cpu' ]]
        then 
            continue
        fi

        num=${key#cpu}
        busy=$((user + nice + system + irq + softirq + steal + guest + nice ))
        idle=$((idle + iowait))
        value="$busy $idle"

        current["$num"]=$value
     done </proc/stat
 }


 print-bar(){
    local keys=$1
    local busy1 idle1 busy2 idle2
    read -r busy1 idle1 <<< "${previous[$key]}"
    read -r busy2 idle2 <<< "${current[$key]}"
    local busy=$((busy2 - busy1))
    local idle=$((idle2 - idle1))
    local total=$((busy + idle))
    local usage=$((1000 * busy / total))
    local int=$((usage/10))
    local frac=$((usage%10))
    local perc=$int.$frac
    # echo "$key is $perc% busy"
    # Progress bar code 
    local num_bars=$((usage*BAR_LENGTH/1000))
    local i 
    local s='['
    for ((i=0; i<num_bars; i++))
    do
        s+=$COLOR1$BAR_CHAR
    done
    for ((i=num_bars;i<BAR_LENGTH;i++))

    do s+=$EMPTY_CHAR
    done
    s+=']'
    echo "$s ${COLOR2}CPU $key$RST $COLOR3$perc%$RST"

}

visualize-data(){
    echo "${DIM}CPU Usage on $HOSTNAME$RST"
    local key
    for key in "${!current[@]}"
    do
        print-bar "$key"
    done
    echo
}

cleanup(){
    printf '\e[?1049l' #disable alternative buffer
    printf '\e[?25h' #show the cursor
}

function update-window-size(){
    echo "column =$COLUMNS"
    if [[ -n $COLUMNS ]]
    then
        local cpus=( "${!current[@]}" )
        local highest_CPU=${cpu[-1]}
        # figure out how much buffer room is needed
        i=$((2 + 1 + 3 + ${#highest_cpu} + 8 ))
        BAR_LENGTH=$((COLUMNS - i))
    fi
}
main(){
    shopt -s checkwinsize
    read-proc
    echo 'waiting for data'
    sleep 1 
    trap cleanup EXIT
    local s
    printf '\e[?1049h' #enable alternative buffer
    printf '\e[?25l' #Hide the cursor
    printf '\e[H' #Move cursor home
    update-window-size
    while true
    do
        copy-data
        read-proc
        printf '\e[H' #Move cursor home
        # printf '\e[2J' #Move cursor home
        clear
        visualize-data
        sleep 1
    done
}

main "$@"
