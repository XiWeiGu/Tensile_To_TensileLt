#!/bin/bash

# 创建临时目录用于处理文件
temp_dir="temp"
#trap 'rm -rf "$temp_dir"' EXIT  # 确保退出时删除临时目录

#Tensile Gemm Args
#[0..7] d: 00 80 60 eb 13 00 00 00 (0x13eb608000)
#[8..15] c: 00 80 60 eb 13 00 00 00 (0x13eb608000)
#[16..23] a: 00 00 60 eb 13 00 00 00 (0x13eb600000)
#[24..31] b: 00 40 60 eb 13 00 00 00 (0x13eb604000)
#[32..35] alpha: 00 00 80 3f (1)
#[36..39] beta: 00 00 00 00 (0)
#[40..43] strideD1: 0a 00 00 00 (10)
#[44..47] strideD2: 00 00 00 00 (0)
#[48..51] strideC1: 0a 00 00 00 (10)
#[52..55] strideC2: 00 00 00 00 (0)
#[56..59] strideA1: 0a 00 00 00 (10)
#[60..63] strideA2: 00 00 00 00 (0)
#[64..67] strideB1: 0a 00 00 00 (10)
#[68..71] strideB2: 00 00 00 00 (0)
#[72..75] size_0: 0a 00 00 00 (10)
#[76..79] size_1: 0a 00 00 00 (10)
#[80..83] size_2: 01 00 00 00 (1)
#[84..87] size_3: 0a 00 00 00 (10)
#[88..91] staggerUIter: 00 00 00 00 (0)
#[92..95] problemNumGroupTiles0: 01 00 00 00 (1)
#[96..99] problemNumGroupTiles1: 01 00 00 00 (1)

#TensileLt gemm Args Version=2
#[0..3] gemm_count: 01 00 00 00 (1)
#[4..7] internalArgs: 01 00 20 02 (35651585)
#[8..11] internalArgs1: 08 00 00 00 (8)
#[12..15] numWorkGroups: 01 00 00 00 (1)
#[16..19] size_0: 04 00 00 00 (4)
#[20..23] size_1: 05 00 00 00 (5)
#[24..27] size_2: 01 00 00 00 (1)
#[28..31] size_3: 06 00 00 00 (6)
#[32..39] d: 00 80 20 e9 13 00 00 00 (0x13e9208000)
#[40..47] c: 00 80 20 e9 13 00 00 00 (0x13e9208000)
#[48..55] a: 00 00 20 e9 13 00 00 00 (0x13e9200000)
#[56..63] b: 00 40 20 e9 13 00 00 00 (0x13e9204000)
#[64..67] strideD1: 05 00 00 00 (5)
#[68..71] strideD2: 00 00 00 00 (0)
#[72..75] strideC1: 05 00 00 00 (5)
#[76..79] strideC2: 00 00 00 00 (0)
#[80..83] strideA1: 06 00 00 00 (6)
#[84..87] strideA2: 00 00 00 00 (0)
#[88..91] strideB1: 05 00 00 00 (5)
#[92..95] strideB2: 00 00 00 00 (0)
#[96..99] alpha: 00 00 80 3f (1)
#[100..103] beta: 00 00 00 00 (0)
#[104..111] scaleAlphaVec: 94 17 85 fb 7f 00 00 00 (0x7ffb851794)

SS0_ARGS="
  unsigned int dummy0,
  unsigned int dummy1,
  unsigned int dummy2,
  unsigned int dummy3,
  unsigned int size0I,
  unsigned int size1J,
  unsigned int sizeK,
  unsigned int sizeL,
  float *D,
  float const * C,
  float const * A,
  float const * B,
  unsigned int const strideD1J,
  unsigned int const strideDK,
  unsigned int const strideC1J,
  unsigned int const strideCK,"
SS1_ARGS="
  float const alpha,
  float const beta)"

DD0_ARGS="
  unsigned int dummy0,
  unsigned int dummy1,
  unsigned int dummy2,
  unsigned int dummy3,
  unsigned int size0I,
  unsigned int size1J,
  unsigned int sizeK,
  unsigned int sizeL,
  double *D,
  double const * C,
  double const * A,
  double const * B,
  unsigned int const strideD1J,
  unsigned int const strideDK,
  unsigned int const strideC1J,
  unsigned int const strideCK,"
DD1_ARGS="
  double const alpha,
  double const beta)"

CC0_ARGS="
  unsigned int dummy0,
  unsigned int dummy1,
  unsigned int dummy2,
  unsigned int dummy3,
  unsigned int size0I,
  unsigned int size1J,
  unsigned int sizeK,
  unsigned int sizeL,
  TensileComplexFloat *D,
  TensileComplexFloat const * C,
  TensileComplexFloat const * A,
  TensileComplexFloat const * B,
  unsigned int const strideD1J,
  unsigned int const strideDK,
  unsigned int const strideC1J,
  unsigned int const strideCK,"
CC1_ARGS="
  TensileComplexFloat const alpha,
  TensileComplexFloat const beta)"

ZZ0_ARGS="
  unsigned int dummy0,
  unsigned int dummy1,
  unsigned int dummy2,
  unsigned int dummy3,
  unsigned int size0I,
  unsigned int size1J,
  unsigned int sizeK,
  unsigned int sizeL,
  TensileComplexDouble *D,
  TensileComplexDouble const * C,
  TensileComplexDouble const * A,
  TensileComplexDouble const * B,
  unsigned int const strideD1J,
  unsigned int const strideDK,
  unsigned int const strideC1J,
  unsigned int const strideCK,"

ZZ1_ARGS="
  TensileComplexDouble const alpha,
  TensileComplexDouble const beta)"

A_TRANS_ARGS="
  unsigned int const strideA0I,
  unsigned int const strideAK,"

A_NO_TRANS_ARGS="
  unsigned int const strideAL,
  unsigned int const strideAK,"

B_TRANS_ARGS="
  unsigned int const strideBL,
  unsigned int const strideBK,"

B_NO_TRANS_ARGS="
  unsigned int const strideB1J,
  unsigned int const strideBK,"

CUSTOM_CONFIG="custom.config:
  InternalSupportParams:
    KernArgsVersion: 2
    SupportUserGSU: False
    SupportCustomWGM: False
    SupportCustomStaggerU: True
    UseUniversalArgs: True"


prefx_decl="extern \"C\""

rm -rf "$temp_dir" 2>/dev/null  # 强制删除（如果存在），忽略错误
mkdir -p "$temp_dir"            # 创建目录（-p 确保父目录存在）


rsync -av --exclude="Tensile_to_tensilelt.sh" ./* "$temp_dir"/
cd $temp_dir

# 遍历当前目录下的所有 .cpp 文件
for file in *.cpp; do
    if [ ! -f "$file" ] || [ "$file" = "Kernels.cpp" ]; then
        continue
    fi

    ########################
    # 构造函数名称 Custom_*_archname
    ########################
    # 提取文件名（不含扩展名）
    filename="${file%.cpp}"

    # 替换开头部分为 "Custom"
    # 匹配第一个下划线前的部分并替换
    new_name=$(echo "$filename" | sed -E 's/^[^_]*_/Custom_/')

    # 替换结尾部分为 "archname"
    # 匹配最后一个下划线后的部分并替换
    func_name=$(echo "$new_name" | sed -E 's/_[^_]*$/_archname/')
    origin_func_name=$func_name

    func_name="__global__ void __launch_bounds__(256) $func_name ("

    ########################
    # 2. 替换函数名称
    ########################
    # 创建临时文件副本
    temp_file1="${origin_func_name}_1.cpp"
    cp "$file" "$temp_file1"

    # 使用 awk 替换整行文本，使用 $func_name 变量
    awk -v func_name="$func_name" '
    /__global__ void/ {
        # 找到包含 __global__ void 的行，替换为函数名
        print func_name;
        next  # 跳过原始行
    }
    { print }  # 打印其他行
    ' "$file" > "$temp_file1"

    echo "处理文件: $file"
    echo "  替换内容: 所有包含 '__global__ void' 的行替换为 '$func_name'"

    ########################
    # 3. 删除原始的参数
    ########################
    temp_file2="${origin_func_name}_2.cpp"

    # 使用 awk 删除指定区域
    awk '
    BEGIN { in_block = 0; print_decl = 0; }

    # 匹配__global__ void行
    /__global__ void/ && !in_block {
        in_block = 1
        print_decl = 1
        print  # 先打印这行
        next
    }

    # 在块中但还没遇到pragma pop
    in_block && !/#pragma clang diagnostic pop/ {
        next  # 跳过中间内容
    }

    # 遇到pragma pop行
    in_block && /#pragma clang diagnostic pop/ {
        print  # 打印这行
        in_block = 0
        next
    }

    # 其他行正常打印
    { print }
    ' "$temp_file1" > "$temp_file2"

    echo "处理文件: $file"
    echo "  删除内容: 从 '__global__ void' 到 '#pragma clang diagnostic pop' 之间的所有行"


    ########################
    # 4. 替换为tensilt参数
    ########################
    temp_file3="${origin_func_name}_3.cpp"
    insert_string=""  # 初始化

    case "$file" in
        *SS*)
            insert_string="$SS0_ARGS"
            ;;
        *DD*)
            insert_string="$DD0_ARGS"
            ;;
        *CC*)
            insert_string="$CC0_ARGS"
            ;;
        *ZZ*)
            insert_string="$ZZ0_ARGS"
            ;;
        *)
            echo "编译普通文件: $func_name"
            insert_string=""
            ;;
    esac

    case "$file" in
        *Ailk*)
            insert_string+="${A_NO_TRANS_ARGS}"  # 追加而不是覆盖
            ;;
        *Alik*)
            insert_string+="${A_TRANS_ARGS}"  # 追加而不是清空
            ;;
    esac

    case "$file" in
        *Bljk*)
            insert_string+="${B_NO_TRANS_ARGS}"  # 追加而不是覆盖
            ;;
        *Bjlk*)
            insert_string+="${B_TRANS_ARGS}"  # 追加而不是清空
            ;;
    esac

    case "$file" in
        *SS*)
            insert_string+="${SS1_ARGS}"  # 追加而不是覆盖
            ;;
        *DD*)
            insert_string+="${DD1_ARGS}"  # 追加而不是覆盖
            ;;
        *CC*)
            insert_string+="${CC1_ARGS}"  # 追加而不是覆盖
            ;;
        *ZZ*)
            insert_string+="${ZZ1_ARGS}"  # 追加而不是覆盖
            ;;
        *)
            echo "编译普通文件: $func_name"
            # 这里可以选择是否清空 insert_string
            # insert_string=""  # 如果不需要清空，就注释掉
            ;;
    esac


    awk -v insert="$insert_string" '
    BEGIN { in_block = 0; print_decl = 0; }

    # 匹配__global__ void行
    /__global__ void/ && !in_block {
        in_block = 1
        print_decl = 1
        print  # 打印声明行
        print insert  # 插入指定字符串
        next
    }

    # 在块中但还没遇到pragma pop
    in_block && !/#pragma clang diagnostic pop/ {
        next  # 跳过中间内容
    }

    # 遇到pragma pop行
    in_block && /#pragma clang diagnostic pop/ {
        print  # 打印这行
        in_block = 0
        next
    }

    # 其他行正常打印
    { print }
    ' "$temp_file2" > "$temp_file3"

    ########################
    # 5. 插入staggerUIterParm参数, 目前手动设置为0
    ########################
    temp_file4="${origin_func_name}_4.cpp"
    sed -i ':a;N;$!ba;s/#pragma clang diagnostic pop\n {/#pragma clang diagnostic pop\n{\nunsigned int staggerUIterParm = 0;/g'  $temp_file3


    ########################
    # 6. 在.h中加入函数声明
    ########################
    func_decl="${prefx_decl}"$'\n'"${func_name}"$'\n'"${insert_string}"";"

    func_header="${filename}.h"

    echo -e "$func_decl" >> ${func_header}

    ########################
    # 7. 修改cpp文件中的头文件路径
    ########################
    sed -i 's|#include *"\(.*/\)\?\([^"]*\)"|#include "\2"|g' $temp_file3

    ########################
    # 8. 编译.s文件
    ########################
    #TODO: Compile .cpp to .s

    ########################
    # 9. 为汇编文件增加custom.config字段
    ########################
    # 在 .end_lggpu_kernel_info 前插入 CUSTOM_CONFIG 变量
    insert_content=$(cat <<EOF
custom.config:
  InternalSupportParams:
    KernArgsVersion: 2
    SupportUserGSU: False
    SupportCustomWGM: False
    SupportCustomStaggerU: True
    UseUniversalArgs: True
EOF
    )
    insert_content="${insert_content}"$'\n'

awk -v insert="$insert_content" '
BEGIN { inserted = 0 }
/lggpu\.kernels:/ {
    if (!inserted) {
        print insert
        inserted = 1
    }
}
{ print }
' "${origin_func_name}.s" > tmp && mv tmp "${origin_func_name}.s"

done
