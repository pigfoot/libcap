# 生成 cap_names.list.h
# 從 capability.h 提取 CAP_* 定義

# 讀取 capability.h
file(READ "${INPUT_FILE}" CONTENT)

# 提取所有 #define CAP_XXX N 行
string(REGEX MATCHALL "#define[ \t]+CAP_[A-Z_]+[ \t]+[0-9]+" MATCHES "${CONTENT}")

# 生成輸出
set(OUTPUT_CONTENT "")
foreach(MATCH ${MATCHES})
    # 解析: #define CAP_XXX N
    string(REGEX REPLACE "#define[ \t]+([A-Z_]+)[ \t]+([0-9]+)" "\\1;\\2" PARTS "${MATCH}")
    list(GET PARTS 0 NAME)
    list(GET PARTS 1 VALUE)

    # 轉換為小寫
    string(TOLOWER "${NAME}" NAME_LOWER)

    # 格式: {"cap_xxx",N},
    string(APPEND OUTPUT_CONTENT "{\"${NAME_LOWER}\",${VALUE}},\n")
endforeach()

# 寫入輸出檔案
file(WRITE "${OUTPUT_FILE}" "${OUTPUT_CONTENT}")
