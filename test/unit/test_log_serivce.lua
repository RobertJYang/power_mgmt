-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local lu = require 'luaunit'
local log_service = require 'log_service'
local file_sec = require 'utils.file'
local utils = require 'mc.utils'
local skynet = require 'skynet'

local log_def_macros = require 'macros.log_def'

TestLogService = {}

function TestLogService:test_log_dump()
    local path = './'
    local ok = pcall(function ()
        log_service:dump_psu_info(path)
    end)
    lu.assertTrue(ok)
end

function TestLogService:test_init()
    local original_client = package.loaded['power_mgmt.client']
    local original_log_service = package.loaded['log_service']

    local captured_cb
    local set_ac_lost_arg
    local mock_client = {}
    function mock_client:SubscribeGPIOACLost(cb)
        captured_cb = cb
    end
    function mock_client:ForeachFruCtrlObjects(fn)
        fn({
            SetACLost_PACKED = function(_, _, v)
                set_ac_lost_arg = v
            end
        })
    end

    package.loaded['power_mgmt.client'] = mock_client
    package.loaded['log_service'] = nil
    local log_service_under_test = require 'log_service'

    local tmp = log_service_under_test.new(nil, {
        AclostRecordTable = function()
            return {
                Id = "AclostRecord",
                ResetFlag = 1,
                Flag = 0,
                CurTime = 0,
                CurTimeSource = "",
                save = function() end
            }
        end
    })
    tmp.get_ac_lost_flag = function() end

    local ok = pcall(function()
        log_service_under_test.init(tmp)
    end)
    lu.assertTrue(ok)
    lu.assertNotNil(captured_cb)
    captured_cb(nil, 'ac_lost_evt')
    lu.assertEquals(tmp.aclost_record.Flag, log_def_macros.PS_POWER_DROP_FLAG)
    lu.assertEquals(tmp.aclost_record.CurTimeSource, 'gpio')
    lu.assertEquals(tmp.event_time_source, 'gpio')
    lu.assertEquals(tmp.event_time, tmp.aclost_record.CurTime)
    lu.assertEquals(set_ac_lost_arg, 1)

    package.loaded['log_service'] = original_log_service
    package.loaded['power_mgmt.client'] = original_client

    local tmp2 = {
        aclost_record = {
            ResetFlag = 0,
            ShieldAclostEventRecord = 1
        },
        sync_reset_type = function() return 0 end
    }

    log_service.get_ac_lost_flag(tmp2)
end

function TestLogService:test_aclost_check_task()
    local aclost_record = {
        Id = "AclostRecord",
        ResetFlag = 1,
        Flag = 85,
        CurTime = 0}
    local bus
    local ok = pcall(function ()
        log_service:aclost_check_task(bus, aclost_record)
    end)
    lu.assertTrue(ok)
end

function TestLogService:test_aclost_check_task_1()
    local aclost_record = {
        Id = "AclostRecord",
        ResetFlag = 2,
        Flag = 85,
        CurTime = 0}
    local bus
    local ok = pcall(function ()
        log_service:aclost_check_task(bus, aclost_record)
    end)
    lu.assertTrue(ok)
end

function TestLogService:test_cal_ac_timestamps()
    log_service.event_time = 31536666
    log_service.event_time_source = "gpio"
    local ok, time = pcall(function ()
        return log_service:cal_ac_timestamps()
    end)
    lu.assertTrue(ok)
    lu.assertEquals(time, os.date("%Y-%m-%d %H:%M:%S UTC", 31536666))

    log_service.event_time = 31536666
    log_service.event_time_source = ""
    local ok, time = pcall(function ()
        return log_service:cal_ac_timestamps()
    end)
    lu.assertTrue(ok)
    lu.assertEquals(time, os.date("%Y-%m-%d %H:%M:%S UTC", 31536966))

    log_service.event_time = 0
    local ok, time = pcall(function ()
        return log_service:cal_ac_timestamps()
    end)
    lu.assertTrue(ok)
    lu.assertEquals(time, os.date("%Y-%m-%d %H:%M:%S UTC", os.time() - 180))
end

function TestLogService:test_dump_log()
    local path = '/'
    log_service.dump_psu_info = function (path)
        return false
    end
    log_service.dump_objs_info = function (path)
        return false
    end
    local ok = pcall(function ()
        log_service:dump_log(path)
    end)
    lu.assertTrue(ok)
end