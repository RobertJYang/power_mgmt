local lu = require 'luaunit'
local pmbus_module = require 'device_tree.adapters.power_mgmt.protocol.pmbus'
local c_psu_object = require 'device.psu'
local psu_service = require 'psu_service'
local base_msg = require 'messages.base'
local custom_msg = require 'messages.custom'
local onepower = require 'device_tree.adapters.OnePower'

local E_OK <const> = nil

local psu_slot_stub = {
    ['SlotNumber'] = 1,
    ['PsuChip'] = { ['bmc.kepler.Chip.BlockIO'] = {} }
}

local function make_read_stub(word_value)
    return function()
        if word_value == nil then error('read failed') end
        return string.pack('H', word_value) .. string.char(0)
    end
end

local function make_byte_read_stub(byte_value)
    return function()
        if byte_value == nil then error('read failed') end
        return string.char(byte_value) .. string.char(0)
    end
end

local original_collection_find = c_psu_object.collection and c_psu_object.collection.find
local function restore_collection_find()
    if original_collection_find then
        c_psu_object.collection.find = original_collection_find
    end
end

TestPmbus = {}

function TestPmbus:test_set_voltage_adjustment_enabled()
    local p = pmbus_module.new(psu_slot_stub)
    local written
    p.chip_read = make_read_stub(0x4400)
    p.chip_write = function(_, _, data) written = string.unpack('H', data:sub(1, 2)) end
    lu.assertIsNil(p:set_output_voltage_adjustment_enabled(true))
    lu.assertEquals(written, 0x4480)
    lu.assertIsNil(p:set_output_voltage_adjustment_enabled(false))
    lu.assertEquals(written, 0x4400)
end

function TestPmbus:test_set_voltage_adjustment_enabled_read_fail()
    local p = pmbus_module.new(psu_slot_stub)
    p.chip_read = function() error('fail') end
    lu.assertFalse(pcall(p.set_output_voltage_adjustment_enabled, p, true))
end

function TestPmbus:test_get_voltage_adjustment_enabled()
    local p = pmbus_module.new(psu_slot_stub)
    p.chip_read = make_read_stub(0x0080)
    lu.assertEquals(p:get_output_voltage_adjustment_enabled(), true)
    p.chip_read = make_read_stub(0x0000)
    lu.assertEquals(p:get_output_voltage_adjustment_enabled(), false)
end

function TestPmbus:test_get_voltage_adjustment_enabled_read_fail()
    local p = pmbus_module.new(psu_slot_stub)
    p.chip_read = function() error('fail') end
    lu.assertFalse(pcall(p.get_output_voltage_adjustment_enabled, p))
end

function TestPmbus:test_set_target_output_voltage_normal()
    local p = pmbus_module.new(psu_slot_stub)
    local written
    p.chip_read = make_byte_read_stub(0x10)
    p.val_to_linear16 = function() return 0x1234 end
    p.chip_write = function(_, _, data) written = string.unpack('H', data:sub(1, 2)) end
    p:set_target_output_voltage(12.5)
    lu.assertEquals(written, 0x1234)
end

function TestPmbus:test_set_target_output_voltage_standby_12_05_rejected()
    local p = pmbus_module.new(psu_slot_stub)
    lu.assertFalse(pcall(p.set_target_output_voltage, p, 12.05))
end

function TestPmbus:test_get_ps_control_data_includes_voltage_adjustment()
    local p = pmbus_module.new(psu_slot_stub)
    p.chip_read = make_read_stub(0x0080)
    local data = p:get_ps_control_data()
    lu.assertEquals(data.output_voltage_adjustment_enabled, true)
    p.chip_read = make_read_stub(0x0000)
    data = p:get_ps_control_data()
    lu.assertEquals(data.output_voltage_adjustment_enabled, false)
end

TestPsuManager = {}

function TestPsuManager:setUp() restore_collection_find() end
function TestPsuManager:tearDown() restore_collection_find() end

function TestPsuManager:test_set_voltage_adjustment_enabled_success()
    local mgr = { ps_id = 1, Power = { methods = { SetOutputVoltageAdjustmentEnabled = function() return E_OK end } } }
    lu.assertEquals(c_psu_object.set_output_voltage_adjustment_enabled(mgr, true), E_OK)
end

function TestPsuManager:test_set_voltage_adjustment_enabled_error_propagates()
    local err = custom_msg.OperationFailed()
    local mgr = { ps_id = 1, Power = { methods = { SetOutputVoltageAdjustmentEnabled = function() return err end } } }
    lu.assertEquals(c_psu_object.set_output_voltage_adjustment_enabled(mgr, true), err)
end

function TestPsuManager:test_set_voltage_adjustment_enabled_pcall_error()
    local mgr = { ps_id = 1, Power = { methods = { SetOutputVoltageAdjustmentEnabled = function() error('fail') end } } }
    local ret = c_psu_object.set_output_voltage_adjustment_enabled(mgr, true)
    lu.assertNotIsNil(ret)
end

function TestPsuManager:test_set_target_output_voltage_success()
    local mgr = { ps_id = 1, Power = { methods = { SetTargetOutputVoltage = function() return E_OK end } } }
    lu.assertEquals(c_psu_object.set_target_output_voltage(mgr, 12.5), E_OK)
end

function TestPsuManager:test_set_target_output_voltage_error_propagates()
    local err = custom_msg.OperationFailed()
    local mgr = { ps_id = 1, Power = { methods = { SetTargetOutputVoltage = function() return err end } } }
    lu.assertEquals(c_psu_object.set_target_output_voltage(mgr, 12.5), err)
end

function TestPsuManager:test_set_target_output_voltage_pcall_error()
    local mgr = { ps_id = 1, Power = { methods = { SetTargetOutputVoltage = function() error('fail') end } } }
    local ret = c_psu_object.set_target_output_voltage(mgr, 12.5)
    lu.assertNotIsNil(ret)
end

TestPsuService = {}

function TestPsuService:setUp() restore_collection_find() end
function TestPsuService:tearDown() restore_collection_find() end

function TestPsuService:test_set_voltage_adjustment_enabled_found()
    c_psu_object.collection.find = function() return { set_output_voltage_adjustment_enabled = function() return E_OK end } end
    lu.assertEquals(psu_service:set_output_voltage_adjustment_enabled(1, true), E_OK)
end

function TestPsuService:test_set_voltage_adjustment_enabled_not_found()
    c_psu_object.collection.find = function() return nil end
    lu.assertEquals(psu_service:set_output_voltage_adjustment_enabled(1, true), base_msg.InternalError())
end

function TestPsuService:test_set_target_output_voltage_found()
    c_psu_object.collection.find = function() return { set_target_output_voltage = function() return E_OK end } end
    lu.assertEquals(psu_service:set_target_output_voltage(1, 12.5), E_OK)
end

function TestPsuService:test_set_target_output_voltage_not_found()
    c_psu_object.collection.find = function() return nil end
    lu.assertEquals(psu_service:set_target_output_voltage(1, 12.5), base_msg.InternalError())
end

local function make_onepower_stub(overrides)
    local stub = {
        WorkMode = 'Enabled',
        OutputVoltageAdjustmentEnabled = false,
        set_resource = function() end,
        psu_slot = {}
    }
    for k, v in pairs(overrides or {}) do stub[k] = v end
    setmetatable(stub, { __index = onepower })
    return stub
end

TestOnePowerVoltageAdjustment = {}

function TestOnePowerVoltageAdjustment:test_set_enabled_workmode_enabled()
    local stub = make_onepower_stub({ psu_slot = { set_output_voltage_adjustment_enabled = function() return E_OK end } })
    lu.assertEquals(stub:set_output_voltage_adjustment_enabled(true), E_OK)
end

function TestOnePowerVoltageAdjustment:test_set_enabled_workmode_standby_rejected()
    lu.assertEquals(make_onepower_stub({ WorkMode = 'StandbySpare', psu_slot = { set_output_voltage_adjustment_enabled = function() return E_OK end } }):set_output_voltage_adjustment_enabled(true).name, custom_msg.OperationFailed().name)
end

function TestOnePowerVoltageAdjustment:test_set_enabled_unsupported()
    lu.assertEquals(make_onepower_stub({ psu_slot = false }):set_output_voltage_adjustment_enabled(true).name, base_msg.ActionNotSupportedMessage.Name)
end

function TestOnePowerVoltageAdjustment:test_set_enabled_updates_property_on_success()
    local updated
    local stub = make_onepower_stub({
        psu_slot = { set_output_voltage_adjustment_enabled = function() return E_OK end },
        set_resource = function(_, prop, val) if prop == 'OutputVoltageAdjustmentEnabled' then updated = val end end
    })
    stub:set_output_voltage_adjustment_enabled(true)
    lu.assertEquals(updated, true)
end

function TestOnePowerVoltageAdjustment:test_set_enabled_no_update_on_fail()
    local updated = false
    local stub = make_onepower_stub({
        psu_slot = { set_output_voltage_adjustment_enabled = function() return base_msg.InternalError() end },
        set_resource = function() updated = true end
    })
    stub:set_output_voltage_adjustment_enabled(true)
    lu.assertFalse(updated)
end

function TestOnePowerVoltageAdjustment:test_get_enabled_supported()
    local stub = make_onepower_stub({ psu_slot = { get_output_voltage_adjustment_enabled = function() return E_OK, true end } })
    local ret, val = stub:get_output_voltage_adjustment_enabled()
    lu.assertEquals(ret, E_OK)
    lu.assertEquals(val, true)
end

function TestOnePowerVoltageAdjustment:test_get_enabled_unsupported()
    lu.assertEquals(make_onepower_stub({ psu_slot = false }):get_output_voltage_adjustment_enabled().name, base_msg.ActionNotSupportedMessage.Name)
end

function TestOnePowerVoltageAdjustment:test_set_target_voltage_adjustment_enabled()
    lu.assertEquals(make_onepower_stub({ OutputVoltageAdjustmentEnabled = true, psu_slot = { set_target_output_voltage = function() return E_OK end } }):set_target_output_voltage(12.5), E_OK)
end

function TestOnePowerVoltageAdjustment:test_set_target_voltage_adjustment_disabled_rejected()
    lu.assertEquals(make_onepower_stub({ psu_slot = { set_target_output_voltage = function() return E_OK end } }):set_target_output_voltage(12.5).name, custom_msg.OperationFailed().name)
end

function TestOnePowerVoltageAdjustment:test_set_target_voltage_standby_rejected()
    lu.assertEquals(make_onepower_stub({ WorkMode = 'StandbySpare', OutputVoltageAdjustmentEnabled = true, psu_slot = { set_target_output_voltage = function() return E_OK end } }):set_target_output_voltage(12.5).name, custom_msg.OperationFailed().name)
end

function TestOnePowerVoltageAdjustment:test_set_target_voltage_unsupported()
    lu.assertEquals(make_onepower_stub({ OutputVoltageAdjustmentEnabled = true, psu_slot = false }):set_target_output_voltage(12.5).name, base_msg.ActionNotSupportedMessage.Name)
end

function TestOnePowerVoltageAdjustment:test_get_target_voltage_supported()
    local stub = make_onepower_stub({ psu_slot = { get_target_output_voltage = function() return E_OK, 12.5 end } })
    local ret, val = stub:get_target_output_voltage()
    lu.assertEquals(ret, E_OK)
    lu.assertEquals(val, 12.5)
end

function TestOnePowerVoltageAdjustment:test_get_target_voltage_unsupported()
    lu.assertEquals(make_onepower_stub({ psu_slot = false }):get_target_output_voltage().name, base_msg.ActionNotSupportedMessage.Name)
end

TestOnePowerWorkModeGuard = {}

function TestOnePowerWorkModeGuard:test_set_work_mode_adjustment_disabled()
    lu.assertEquals(make_onepower_stub({ psu_slot = { set_work_mode = function() return E_OK end } }):set_work_mode('StandbySpare'), E_OK)
end

function TestOnePowerWorkModeGuard:test_set_work_mode_adjustment_enabled_rejected()
    lu.assertEquals(make_onepower_stub({ OutputVoltageAdjustmentEnabled = true, psu_slot = { set_work_mode = function() return E_OK end } }):set_work_mode('StandbySpare').name, custom_msg.OperationFailed().name)
end

function TestOnePowerWorkModeGuard:test_set_work_mode_unsupported()
    lu.assertEquals(make_onepower_stub({ psu_slot = false }):set_work_mode('StandbySpare').name, base_msg.ActionNotSupportedMessage.Name)
end

function TestOnePowerWorkModeGuard:test_set_deep_sleep_adjustment_disabled()
    lu.assertEquals(make_onepower_stub({ psu_slot = { set_sleep_mode = function() return E_OK end } }):set_sleep_mode('DeepSleep'), E_OK)
end

function TestOnePowerWorkModeGuard:test_set_deep_sleep_adjustment_enabled_rejected()
    lu.assertEquals(make_onepower_stub({ OutputVoltageAdjustmentEnabled = true, psu_slot = { set_sleep_mode = function() return E_OK end } }):set_sleep_mode('DeepSleep').name, custom_msg.OperationFailed().name)
end

function TestOnePowerWorkModeGuard:test_set_sleep_mode_normal_allowed_with_adjustment()
    lu.assertEquals(make_onepower_stub({ OutputVoltageAdjustmentEnabled = true, psu_slot = { set_sleep_mode = function() return E_OK end } }):set_sleep_mode('Normal'), E_OK)
end

function TestOnePowerWorkModeGuard:test_set_sleep_mode_unsupported()
    lu.assertEquals(make_onepower_stub({ psu_slot = false }):set_sleep_mode('DeepSleep').name, base_msg.ActionNotSupportedMessage.Name)
end

local function create_callback(callback_prop, work_mode, voltage_adj_enabled)
    local callback
    local self_ref = {
        WorkMode = work_mode,
        OutputVoltageAdjustmentEnabled = voltage_adj_enabled,
        SleepMode = 'Normal',
        set_resource = function(self, prop, value)
            if prop == 'WorkMode' then self.WorkMode = value
            elseif prop == 'OutputVoltageAdjustmentEnabled' then self.OutputVoltageAdjustmentEnabled = value
            elseif prop == 'SleepMode' then self.SleepMode = value
            elseif prop == 'DeepSleepEnabled' then self.DeepSleepEnabled = value
            elseif prop == 'NormalAndRedundancySupported' then self.NormalAndRedundancySupported = value
            end
        end,
        psu_slot = {
            fetch_property = function(_, prop, cb)
                if prop == callback_prop then callback = cb end
            end
        }
    }
    onepower.fetch_property(self_ref)
    return self_ref, callback
end

TestOnePowerCallbackGuards = {}

function TestOnePowerCallbackGuards:test_ps_control_data_active_mode_no_adjustment()
    local s, cb = create_callback('ps_control_data', 'Enabled', false)
    cb({ work_mode = 'Enabled', sleep_mode = 'Normal', output_voltage_adjustment_enabled = false })
    lu.assertEquals(s.OutputVoltageAdjustmentEnabled, false)
    lu.assertEquals(s.WorkMode, 'Enabled')
end

function TestOnePowerCallbackGuards:test_ps_control_data_manual_enable_blocks_workmode()
    local s, cb = create_callback('ps_control_data', 'Enabled', false)
    cb({ work_mode = 'StandbySpare', sleep_mode = 'Normal', output_voltage_adjustment_enabled = true })
    lu.assertEquals(s.OutputVoltageAdjustmentEnabled, true)
    lu.assertEquals(s.WorkMode, 'Enabled')
end

function TestOnePowerCallbackGuards:test_ps_control_data_standby_bit7_not_adjustment()
    local s, cb = create_callback('ps_control_data', 'StandbySpare', false)
    cb({ work_mode = 'StandbySpare', sleep_mode = 'Normal', output_voltage_adjustment_enabled = true })
    lu.assertEquals(s.OutputVoltageAdjustmentEnabled, false)
    lu.assertEquals(s.WorkMode, 'StandbySpare')
end

function TestOnePowerCallbackGuards:test_ps_control_data_adjustment_enabled_blocks_workmode()
    local s, cb = create_callback('ps_control_data', 'Enabled', true)
    cb({ work_mode = 'StandbySpare', sleep_mode = 'Normal', output_voltage_adjustment_enabled = true })
    lu.assertEquals(s.WorkMode, 'Enabled')
    lu.assertEquals(s.OutputVoltageAdjustmentEnabled, true)
end

function TestOnePowerCallbackGuards:test_ps_control_data_nil_voltage_adjustment_skips()
    local s, cb = create_callback('ps_control_data', 'Enabled', false)
    cb({ work_mode = 'Enabled', sleep_mode = 'Normal' })
    lu.assertEquals(s.OutputVoltageAdjustmentEnabled, false)
end

function TestOnePowerCallbackGuards:test_sleep_mode_deep_sleep_adjustment_disabled()
    local s, cb = create_callback('sleep_mode', 'Enabled', false)
    cb('DeepSleep')
    lu.assertEquals(s.WorkMode, 'StandbySpare')
end

function TestOnePowerCallbackGuards:test_sleep_mode_deep_sleep_adjustment_enabled_blocks()
    local s, cb = create_callback('sleep_mode', 'Enabled', true)
    cb('DeepSleep')
    lu.assertEquals(s.WorkMode, 'Enabled')
end

function TestOnePowerCallbackGuards:test_sleep_mode_normal_no_workmode_change()
    local s, cb = create_callback('sleep_mode', 'StandbySpare', false)
    cb('Normal')
    lu.assertEquals(s.WorkMode, 'StandbySpare')
end

TestApp = {}

function TestApp:setUp() restore_collection_find() end
function TestApp:tearDown() restore_collection_find() end

function TestApp:test_set_voltage_adjustment_enabled_success()
    local power_mgmt_app = require 'power_mgmt_app'
    c_psu_object.collection.find = function() return { SlotNumber = 1 } end
    power_mgmt_app.psu_service = { set_output_voltage_adjustment_enabled = function() return E_OK end }
    lu.assertTrue(pcall(power_mgmt_app.set_output_voltage_adjustment_enabled, power_mgmt_app, nil, { path = '/test' }, true))
end

function TestApp:test_set_voltage_adjustment_enabled_failed()
    local power_mgmt_app = require 'power_mgmt_app'
    c_psu_object.collection.find = function() return { SlotNumber = 1 } end
    power_mgmt_app.psu_service = { set_output_voltage_adjustment_enabled = function() return 'error' end }
    lu.assertFalse(pcall(power_mgmt_app.set_output_voltage_adjustment_enabled, power_mgmt_app, nil, { path = '/test' }, true))
end

function TestApp:test_set_target_output_voltage_success()
    local power_mgmt_app = require 'power_mgmt_app'
    c_psu_object.collection.find = function() return { SlotNumber = 1 } end
    power_mgmt_app.psu_service = { set_target_output_voltage = function() return E_OK end }
    lu.assertTrue(pcall(power_mgmt_app.set_target_output_voltage, power_mgmt_app, nil, { path = '/test' }, 12.5))
end

function TestApp:test_set_target_output_voltage_failed()
    local power_mgmt_app = require 'power_mgmt_app'
    c_psu_object.collection.find = function() return { SlotNumber = 1 } end
    power_mgmt_app.psu_service = { set_target_output_voltage = function() return 'error' end }
    lu.assertFalse(pcall(power_mgmt_app.set_target_output_voltage, power_mgmt_app, nil, { path = '/test' }, 12.5))
end

os.exit(lu.LuaUnit.run())
