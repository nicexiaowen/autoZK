#!/bin/bash
#用于通过配置文件中的zk地址,来获取leader节点
#Usage: autoZk 10.73.16.188:2181,10.73.16.189:2181,10.77.115.119:2181,10.69.2.225:2181,10.182.16.135:2181,10.182.16.138:2181,1.1.1.1:2181


#while getopts  p:l:  OPTION
#  do
#     case "$OPTION"  in
#         p)ip=$OPTARG;;
#         l)loginip=$OPTARG;;
#         *) echo "input error! please check your input."; usage ; exit 1; ;;
#    esac
#  done

if [[ -n `echo $1|grep ','` ]];then
    #ip=$1
    #OLD_IFS="$IFS" 
    #IFS="," 
    #zk_arry=($ip) 
    #echo -e "${zk_arry[@]}"
    #IFS="$OLD_IFS"
    zk_array=(`echo $1 |sed 's/,/ /g'`)
elif [[ -z $1 ]];then
    echo "请输入ip,感谢配合"
    exit
elif [[ $1 = '-l' ]];then
    if [[ -n `echo $2|grep ':'` ]];then
        /usr/local/zookeeper-3.4.8/bin/zkCli.sh -server $2
    else
       /usr/local/zookeeper-3.4.8/bin/zkCli.sh -server $2:2181
    fi
    echo -e "\n"
    exit
elif [[ -n $1 ]] && [[ -n `echo $1|grep ':'` ]];then
    zk_array=$1
else
    echo "输入有误,请重新输入,格式为ip:port,默认端口2181"
    exit
fi

function print_leader_info(){
    leader_array=$1
    for i in ${!leader_array[@]}
        do
            zk_ip=`echo ${leader_array[$i]} | cut -d : -f 1`
            zk_port=`echo ${leader_array[$i]} | cut -d : -f 2`
            zk_stats=`echo stats | nc $zk_ip $zk_port 2>/dev/null`
            echo -e "Zookeeper: $zk_ip (\033[94m`echo $zk_stats|awk -F ',' '{print $1}'`\033[0m \033[93m`echo $zk_stats|awk -F 'Latency' '{ print "Latency:"$2""}'|awk -F 'Zxid' '{print $1}'`\033[0m)"
        done
}

function print_follow_info(){
    follow_array=("$@")
    echo -e "        \`- Followers:${#follow_array[@]}"
    for i in ${!follow_array[@]}
        do
            zk_ip=`echo ${follow_array[$i]} | cut -d : -f 1`
            zk_port=`echo ${follow_array[$i]} | cut -d : -f 2`
            zk_stats=`echo stats | nc $zk_ip $zk_port`
            echo -e "        --  $zk_ip (\033[94m`echo $zk_stats|awk -F ',' '{print $1}'`\033[0m \033[93m`echo $zk_stats|awk -F 'Latency' '{print "Latency:"$2""}'|awk -F 'Zxid' '{print $1}'`\033[0m)"
        done
}

for i in ${!zk_array[@]}
    do
        zk_ip=`echo ${zk_array[$i]} | cut -d : -f 1`
        zk_port=`echo ${zk_array[$i]} | cut -d : -f 2`
        if [[ -z $zk_port ]];then
            zk_port=2181
        fi
        
        zk_stats=`echo stats | nc $zk_ip $zk_port 2>/dev/null`
        if [ $? -eq 0 ];then
            if [[ -n `echo $zk_stats|grep leader` ]];then
                leader_array=${zk_array[$i]}
                unset zk_array[$i]        
            fi
        else
            echo -e "\033[91;5m\033[01m当前挂掉的节点为：${zk_array[$i]}\033[0m"
            unset zk_array[$i]
        fi
    done

follow_array=${zk_array[@]}
echo -e "\033[92m\033[01m当前存活的节点为：${leader_array[@]} ${follow_array[@]} \033[0m"
print_leader_info ${leader_array[@]}
print_follow_info ${follow_array[@]}
echo -e "\033[92m==================================================华丽的分割线==================================================\033[0m"
