-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local lu = require 'luaunit'

TestPowerMgmtApp = {}

function TestPowerMgmtApp:test_init_debug_service()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    local bus = ''
    local tmp = {
        power_debug_service_class = {
            new = function (b)
                return 1
            end
        },
        debug_service_enable = false
    }
    local ok = pcall(function ()
        return power_mgmt_app.init_debug_service(tmp, bus)
    end)
    lu.assertEquals(ok, true)
    lu.assertEquals(tmp.debug_service_enable, true)
end

function TestPowerMgmtApp:test_create_debug_service()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    local tmp = {
        debug_service_enable = true,
        power_mgmt_debug_service = {
            CreateOnePowerDebug = function ()
                return
            end
        }
    }
    local psu_object = {
        ObjectName = 'OnePower_0_010109'
    }
    local ok = pcall(function ()
        power_mgmt_app.create_debug_service(tmp, psu_object)
    end)
    lu.assertEquals(ok, true)
end


function TestPowerMgmtApp:test_register_debug_rpc_methods()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    local tmp = {
        power_debug_service_class = {
            implement_methods = function ()
                return
            end
        },
        power_mgmt_debug_service = {
            implement_methods = function ()
                return
            end
        }
    }
    local ok = pcall(function ()
        power_mgmt_app.register_debug_rpc_methods(tmp)
    end)
    lu.assertEquals(ok, true)
end

function TestPowerMgmtApp:test_on_reboot_prepare()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    local monitor_stop_status = false
    local tmp = {
        psu_service = {
            psm_monitor_stop = function ()
                monitor_stop_status = true
                return
            end
        }
    }
    local ok = pcall(function ()
        power_mgmt_app.on_reboot_prepare(tmp)
    end)
    lu.assertEquals(ok, true)
    lu.assertEquals(monitor_stop_status, true)
end

function TestPowerMgmtApp:test_on_reboot_cancel()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    local monitor_start_status = false
    local tmp = {
        psu_service = {
            psm_monitor_start = function ()
                monitor_start_status = true
                return
            end
        }
    }
    local ok = pcall(function ()
        power_mgmt_app.on_reboot_cancel(tmp)
    end)
    lu.assertEquals(ok, true)
    lu.assertEquals(monitor_start_status, true)
end

function TestPowerMgmtApp:test_set_power_reset_type()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    power_mgmt_app.psu_service = {
        set_power_reset_type = function (...)
            return
        end
    }
    local ok = pcall(function ()
        power_mgmt_app:set_power_reset_type(nil, {SlotNumber = 1}, "ForceRestart")
    end)
    lu.assertEquals(ok, true)
end

local E_OK <const> = nil -- 函数执行成功返回nil
local E_FAILED <const> = '' -- 空错误信息
function TestPowerMgmtApp:test_set_power_capacitor_enable_1()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    power_mgmt_app.psu_service = {
        set_power_capacitor_enable = function (...)
            return E_OK
        end
    }
    local psu = {}
    psu.SlotNumber = 1
    local c_psu_object = require 'device.psu'
    lu.assertEquals(c_psu_object ~= nil, true)
    c_psu_object.collection.find = function (...)
        return psu
    end
    local ok = pcall(function ()
        power_mgmt_app:set_power_capacitor_enable(nil, {SlotNumber = 1}, "ForceOff")
    end)
    lu.assertEquals(ok, true)
    power_mgmt_app.psu_service = {
        set_power_capacitor_enable = function (...)
            return E_FAILED
        end
    }
    ok = pcall(function ()
        power_mgmt_app:set_power_capacitor_enable(nil, {SlotNumber = 1}, "ForceOff")
    end)
    lu.assertEquals(ok, false)
end

function TestPowerMgmtApp:test_on_delete_object()
    local mock_data = {
        psu_service = {
            delete_psu_slot_object = function()
                return true
            end
        }
    }
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    local ok = pcall(function()
        return power_mgmt_app.on_delete_object(mock_data, 'PsuSlot', '', '')
    end)
    lu.assertEquals(ok, true)
end

function TestPowerMgmtApp:test_reset_power_distribution_metrics()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    
    -- 保存原始的mc_utils.time函数
    local mc_utils = require 'mc.utils'
    local original_time = mc_utils.time
    local original_date_format = mc_utils.date_format
    
    -- 模拟当前时间
    local mock_time = { tv_sec = 1234567890, tv_usec = 0 }
    mc_utils.time = function() return mock_time end
    
    -- 模拟日期格式化
    local expected_time_str = '2009-02-13T23:31:30Z'
    mc_utils.date_format = function(sec, format, utc) return expected_time_str end
    
    -- 测试用对象
    local test_obj = {
        EnergykWh = 100.5,
        EnergySensorResetTime = ''
    }
    
    -- 调用被测试函数
    power_mgmt_app:reset_power_distribution_metrics(nil, test_obj)
    
    -- 验证结果
    lu.assertEquals(test_obj.EnergykWh, 0)
    lu.assertEquals(test_obj.EnergySensorResetTime, expected_time_str)
    
    -- 测试当obj为nil时的情况（不应该出错）
    local ok = pcall(function()
        power_mgmt_app:reset_power_distribution_metrics(nil, nil)
    end)
    lu.assertEquals(ok, true)
    
    -- 恢复原始函数
    mc_utils.time = original_time
    mc_utils.date_format = original_date_format
end

function TestPowerMgmtApp:test_set_power_distribution_transfer_control()
    local power_mgmt_app = require 'power_mgmt_app'
    lu.assertEquals(power_mgmt_app ~= nil, true)
    
    -- 模拟c_psu_object.collection.fold方法
    local c_psu_object = require 'device.psu'
    lu.assertEquals(c_psu_object ~= nil, true)
    
    -- 仅测试没有set_power_supply_circuit方法的PSU对象的情况
    c_psu_object.collection.fold = function(self, func)
        -- 模拟没有set_power_supply_circuit方法的PSU对象
        func(nil, {})
    end
    
    local obj = { ActiveMainsId = "0" }
    local ctx = {}
    
    local ok = pcall(function()
        power_mgmt_app:set_power_distribution_transfer_control(ctx, obj)
    end)
    
    lu.assertEquals(ok, true)
end

