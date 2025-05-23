-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local lu = require 'luaunit'
local utils = require 'power_mgmt_utils'

TestPowerMgmtUtils = {}

function TestPowerMgmtUtils:test_get_version()
    local tmp = {}
    local version = utils.cfgs.get_version(tmp)
    lu.assertEquals(version, nil)

    tmp = {
        cfgs = {
            Firmware1 = {
                version = 'null'
            }
        }
    }
    version = utils.cfgs.get_version(tmp)
    lu.assertEquals(version, 'null')

    tmp = {
        cfgs = {
            Firmware1 = {
                version = 'DC:104 PFC:104'
            }
        }
    }
    version = utils.cfgs.get_version(tmp)
    lu.assertEquals(version, 'DC:104 PFC:104')
    tmp = {
        cfgs = {
            Firmware1 = {
                version = ''
            }
        }
    }
    version = utils.cfgs.get_version(tmp)
    lu.assertEquals(version, '')
end

function TestPowerMgmtUtils:test_get_power_upgrade_flag_and_slot_number()
    local tmp = {
        power_upgrade_slot_numbers = {},
        is_perform_upgrade = true
    }
    -- 空字符串
    local slot_number = ''
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, true)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 单个电源
    slot_number = '1'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, true)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), 1)
    -- 多个电源
    slot_number = '1,2'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, true)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), 1)
    -- 逗号结尾
    slot_number = '1,'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 存在空格
    slot_number = '1, 2'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 单电源前导0
    slot_number = '01'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 多个电源前导0
    slot_number = '1,02'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 电源存在小数点
    slot_number = '1.1'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 电源存在字符
    slot_number = 'a'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
    -- 重复电源槽位
    slot_number = '1,1'
    utils.get_power_upgrade_flag_and_slot_number(tmp, slot_number)
    lu.assertEquals(tmp.is_perform_upgrade, false)
    lu.assertEquals(next(tmp.power_upgrade_slot_numbers), nil)
end