-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

return {
    RESET_TYPE = {
        power_up    = 0,
        EXT_WDT_KEY = 1,
        IN_WDT_UP   = 2
    },
    GPIO_AC_LOST_ACT_NUM = 64,
    GPIO_AC_LOST_INT_NUM = 0,

    PS_POWER_DROP_FLAG = 0x55,
    BLACK_BOX_LINE_LEN = 16,
    PS_BLACK_BOX_FILE = '/var/log/ps_black_box.log',
    PS_BLACK_BOX_MAX_SIZE = 30000,

    ACLOST_TASK_DELAY = 2 * 1000
}
