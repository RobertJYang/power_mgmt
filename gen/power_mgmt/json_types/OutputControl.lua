-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--          http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.
local validate = require 'mc.validate'
local utils = require 'mc.utils'
local mdb = require 'mc.mdb'

local OutputControl = {}

---@class OutputControl.TargetOutputVoltage
---@field TargetOutputVoltage number
local TTargetOutputVoltage = {}
TTargetOutputVoltage.__index = TTargetOutputVoltage
TTargetOutputVoltage.group = {}

local function TTargetOutputVoltage_from_obj(obj)
    return setmetatable(obj, TTargetOutputVoltage)
end

function TTargetOutputVoltage.new(TargetOutputVoltage)
    return TTargetOutputVoltage_from_obj({TargetOutputVoltage = TargetOutputVoltage})
end
---@param obj OutputControl.TargetOutputVoltage
function TTargetOutputVoltage:init_from_obj(obj)
    self.TargetOutputVoltage = obj.TargetOutputVoltage
end

function TTargetOutputVoltage:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TTargetOutputVoltage.group)
end

TTargetOutputVoltage.from_obj = TTargetOutputVoltage_from_obj

TTargetOutputVoltage.proto_property = {'TargetOutputVoltage'}

TTargetOutputVoltage.default = {0}

TTargetOutputVoltage.struct = {{name = 'TargetOutputVoltage', is_array = false, struct = nil}}

function TTargetOutputVoltage:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'TargetOutputVoltage', self.TargetOutputVoltage, 'double', true, errs, need_convert)

    TTargetOutputVoltage:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TTargetOutputVoltage.proto_property, errs, need_convert)
    return self
end

function TTargetOutputVoltage:unpack(_)
    return self.TargetOutputVoltage
end

OutputControl.TargetOutputVoltage = TTargetOutputVoltage

---@class OutputControl.OutputVoltageAdjustmentEnabled
---@field OutputVoltageAdjustmentEnabled boolean
local TOutputVoltageAdjustmentEnabled = {}
TOutputVoltageAdjustmentEnabled.__index = TOutputVoltageAdjustmentEnabled
TOutputVoltageAdjustmentEnabled.group = {}

local function TOutputVoltageAdjustmentEnabled_from_obj(obj)
    return setmetatable(obj, TOutputVoltageAdjustmentEnabled)
end

function TOutputVoltageAdjustmentEnabled.new(OutputVoltageAdjustmentEnabled)
    return TOutputVoltageAdjustmentEnabled_from_obj({OutputVoltageAdjustmentEnabled = OutputVoltageAdjustmentEnabled})
end
---@param obj OutputControl.OutputVoltageAdjustmentEnabled
function TOutputVoltageAdjustmentEnabled:init_from_obj(obj)
    self.OutputVoltageAdjustmentEnabled = obj.OutputVoltageAdjustmentEnabled
end

function TOutputVoltageAdjustmentEnabled:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TOutputVoltageAdjustmentEnabled.group)
end

TOutputVoltageAdjustmentEnabled.from_obj = TOutputVoltageAdjustmentEnabled_from_obj

TOutputVoltageAdjustmentEnabled.proto_property = {'OutputVoltageAdjustmentEnabled'}

TOutputVoltageAdjustmentEnabled.default = {false}

TOutputVoltageAdjustmentEnabled.struct = {{name = 'OutputVoltageAdjustmentEnabled', is_array = false, struct = nil}}

function TOutputVoltageAdjustmentEnabled:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'OutputVoltageAdjustmentEnabled', self.OutputVoltageAdjustmentEnabled, 'bool', true,
        errs, need_convert)

    TOutputVoltageAdjustmentEnabled:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TOutputVoltageAdjustmentEnabled.proto_property, errs, need_convert)
    return self
end

function TOutputVoltageAdjustmentEnabled:unpack(_)
    return self.OutputVoltageAdjustmentEnabled
end

OutputControl.OutputVoltageAdjustmentEnabled = TOutputVoltageAdjustmentEnabled

---@class OutputControl.OutputPowerLimitWatts
---@field OutputPowerLimitWatts integer
local TOutputPowerLimitWatts = {}
TOutputPowerLimitWatts.__index = TOutputPowerLimitWatts
TOutputPowerLimitWatts.group = {}

local function TOutputPowerLimitWatts_from_obj(obj)
    return setmetatable(obj, TOutputPowerLimitWatts)
end

function TOutputPowerLimitWatts.new(OutputPowerLimitWatts)
    return TOutputPowerLimitWatts_from_obj({OutputPowerLimitWatts = OutputPowerLimitWatts})
end
---@param obj OutputControl.OutputPowerLimitWatts
function TOutputPowerLimitWatts:init_from_obj(obj)
    self.OutputPowerLimitWatts = obj.OutputPowerLimitWatts
end

function TOutputPowerLimitWatts:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TOutputPowerLimitWatts.group)
end

TOutputPowerLimitWatts.from_obj = TOutputPowerLimitWatts_from_obj

TOutputPowerLimitWatts.proto_property = {'OutputPowerLimitWatts'}

TOutputPowerLimitWatts.default = {0}

TOutputPowerLimitWatts.struct = {{name = 'OutputPowerLimitWatts', is_array = false, struct = nil}}

function TOutputPowerLimitWatts:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'OutputPowerLimitWatts', self.OutputPowerLimitWatts, 'uint32', true, errs, need_convert)

    TOutputPowerLimitWatts:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TOutputPowerLimitWatts.proto_property, errs, need_convert)
    return self
end

function TOutputPowerLimitWatts:unpack(_)
    return self.OutputPowerLimitWatts
end

OutputControl.OutputPowerLimitWatts = TOutputPowerLimitWatts

---@class OutputControl.SetTargetOutputVoltageRsp
local TSetTargetOutputVoltageRsp = {}
TSetTargetOutputVoltageRsp.__index = TSetTargetOutputVoltageRsp
TSetTargetOutputVoltageRsp.group = {}

local function TSetTargetOutputVoltageRsp_from_obj(obj)
    return setmetatable(obj, TSetTargetOutputVoltageRsp)
end

function TSetTargetOutputVoltageRsp.new()
    return TSetTargetOutputVoltageRsp_from_obj({})
end
---@param obj OutputControl.SetTargetOutputVoltageRsp
function TSetTargetOutputVoltageRsp:init_from_obj(obj)

end

function TSetTargetOutputVoltageRsp:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSetTargetOutputVoltageRsp.group)
end

TSetTargetOutputVoltageRsp.from_obj = TSetTargetOutputVoltageRsp_from_obj

TSetTargetOutputVoltageRsp.proto_property = {}

TSetTargetOutputVoltageRsp.default = {}

TSetTargetOutputVoltageRsp.struct = {}

function TSetTargetOutputVoltageRsp:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    TSetTargetOutputVoltageRsp:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSetTargetOutputVoltageRsp.proto_property, errs, need_convert)
    return self
end

function TSetTargetOutputVoltageRsp:unpack(_)
end

OutputControl.SetTargetOutputVoltageRsp = TSetTargetOutputVoltageRsp

---@class OutputControl.SetTargetOutputVoltageReq
---@field TargetOutputVoltage number
local TSetTargetOutputVoltageReq = {}
TSetTargetOutputVoltageReq.__index = TSetTargetOutputVoltageReq
TSetTargetOutputVoltageReq.group = {}

local function TSetTargetOutputVoltageReq_from_obj(obj)
    return setmetatable(obj, TSetTargetOutputVoltageReq)
end

function TSetTargetOutputVoltageReq.new(TargetOutputVoltage)
    return TSetTargetOutputVoltageReq_from_obj({TargetOutputVoltage = TargetOutputVoltage})
end
---@param obj OutputControl.SetTargetOutputVoltageReq
function TSetTargetOutputVoltageReq:init_from_obj(obj)
    self.TargetOutputVoltage = obj.TargetOutputVoltage
end

function TSetTargetOutputVoltageReq:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSetTargetOutputVoltageReq.group)
end

TSetTargetOutputVoltageReq.from_obj = TSetTargetOutputVoltageReq_from_obj

TSetTargetOutputVoltageReq.proto_property = {'TargetOutputVoltage'}

TSetTargetOutputVoltageReq.default = {0}

TSetTargetOutputVoltageReq.struct = {{name = 'TargetOutputVoltage', is_array = false, struct = nil}}

function TSetTargetOutputVoltageReq:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'TargetOutputVoltage', self.TargetOutputVoltage, 'double', false, errs, need_convert)

    TSetTargetOutputVoltageReq:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSetTargetOutputVoltageReq.proto_property, errs, need_convert)
    return self
end

function TSetTargetOutputVoltageReq:unpack(_)
    return self.TargetOutputVoltage
end

OutputControl.SetTargetOutputVoltageReq = TSetTargetOutputVoltageReq

---@class OutputControl.SetOutputVoltageAdjustmentEnabledRsp
local TSetOutputVoltageAdjustmentEnabledRsp = {}
TSetOutputVoltageAdjustmentEnabledRsp.__index = TSetOutputVoltageAdjustmentEnabledRsp
TSetOutputVoltageAdjustmentEnabledRsp.group = {}

local function TSetOutputVoltageAdjustmentEnabledRsp_from_obj(obj)
    return setmetatable(obj, TSetOutputVoltageAdjustmentEnabledRsp)
end

function TSetOutputVoltageAdjustmentEnabledRsp.new()
    return TSetOutputVoltageAdjustmentEnabledRsp_from_obj({})
end
---@param obj OutputControl.SetOutputVoltageAdjustmentEnabledRsp
function TSetOutputVoltageAdjustmentEnabledRsp:init_from_obj(obj)

end

function TSetOutputVoltageAdjustmentEnabledRsp:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSetOutputVoltageAdjustmentEnabledRsp.group)
end

TSetOutputVoltageAdjustmentEnabledRsp.from_obj = TSetOutputVoltageAdjustmentEnabledRsp_from_obj

TSetOutputVoltageAdjustmentEnabledRsp.proto_property = {}

TSetOutputVoltageAdjustmentEnabledRsp.default = {}

TSetOutputVoltageAdjustmentEnabledRsp.struct = {}

function TSetOutputVoltageAdjustmentEnabledRsp:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    TSetOutputVoltageAdjustmentEnabledRsp:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSetOutputVoltageAdjustmentEnabledRsp.proto_property, errs, need_convert)
    return self
end

function TSetOutputVoltageAdjustmentEnabledRsp:unpack(_)
end

OutputControl.SetOutputVoltageAdjustmentEnabledRsp = TSetOutputVoltageAdjustmentEnabledRsp

---@class OutputControl.SetOutputVoltageAdjustmentEnabledReq
---@field OutputVoltageAdjustmentEnabled boolean
local TSetOutputVoltageAdjustmentEnabledReq = {}
TSetOutputVoltageAdjustmentEnabledReq.__index = TSetOutputVoltageAdjustmentEnabledReq
TSetOutputVoltageAdjustmentEnabledReq.group = {}

local function TSetOutputVoltageAdjustmentEnabledReq_from_obj(obj)
    return setmetatable(obj, TSetOutputVoltageAdjustmentEnabledReq)
end

function TSetOutputVoltageAdjustmentEnabledReq.new(OutputVoltageAdjustmentEnabled)
    return TSetOutputVoltageAdjustmentEnabledReq_from_obj({
        OutputVoltageAdjustmentEnabled = OutputVoltageAdjustmentEnabled
    })
end
---@param obj OutputControl.SetOutputVoltageAdjustmentEnabledReq
function TSetOutputVoltageAdjustmentEnabledReq:init_from_obj(obj)
    self.OutputVoltageAdjustmentEnabled = obj.OutputVoltageAdjustmentEnabled
end

function TSetOutputVoltageAdjustmentEnabledReq:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSetOutputVoltageAdjustmentEnabledReq.group)
end

TSetOutputVoltageAdjustmentEnabledReq.from_obj = TSetOutputVoltageAdjustmentEnabledReq_from_obj

TSetOutputVoltageAdjustmentEnabledReq.proto_property = {'OutputVoltageAdjustmentEnabled'}

TSetOutputVoltageAdjustmentEnabledReq.default = {false}

TSetOutputVoltageAdjustmentEnabledReq.struct = {
    {name = 'OutputVoltageAdjustmentEnabled', is_array = false, struct = nil}
}

function TSetOutputVoltageAdjustmentEnabledReq:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'OutputVoltageAdjustmentEnabled', self.OutputVoltageAdjustmentEnabled, 'bool', false,
        errs, need_convert)

    TSetOutputVoltageAdjustmentEnabledReq:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSetOutputVoltageAdjustmentEnabledReq.proto_property, errs, need_convert)
    return self
end

function TSetOutputVoltageAdjustmentEnabledReq:unpack(_)
    return self.OutputVoltageAdjustmentEnabled
end

OutputControl.SetOutputVoltageAdjustmentEnabledReq = TSetOutputVoltageAdjustmentEnabledReq

---@class OutputControl.SetOutputPowerLimitWattsRsp
local TSetOutputPowerLimitWattsRsp = {}
TSetOutputPowerLimitWattsRsp.__index = TSetOutputPowerLimitWattsRsp
TSetOutputPowerLimitWattsRsp.group = {}

local function TSetOutputPowerLimitWattsRsp_from_obj(obj)
    return setmetatable(obj, TSetOutputPowerLimitWattsRsp)
end

function TSetOutputPowerLimitWattsRsp.new()
    return TSetOutputPowerLimitWattsRsp_from_obj({})
end
---@param obj OutputControl.SetOutputPowerLimitWattsRsp
function TSetOutputPowerLimitWattsRsp:init_from_obj(obj)

end

function TSetOutputPowerLimitWattsRsp:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSetOutputPowerLimitWattsRsp.group)
end

TSetOutputPowerLimitWattsRsp.from_obj = TSetOutputPowerLimitWattsRsp_from_obj

TSetOutputPowerLimitWattsRsp.proto_property = {}

TSetOutputPowerLimitWattsRsp.default = {}

TSetOutputPowerLimitWattsRsp.struct = {}

function TSetOutputPowerLimitWattsRsp:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    TSetOutputPowerLimitWattsRsp:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSetOutputPowerLimitWattsRsp.proto_property, errs, need_convert)
    return self
end

function TSetOutputPowerLimitWattsRsp:unpack(_)
end

OutputControl.SetOutputPowerLimitWattsRsp = TSetOutputPowerLimitWattsRsp

---@class OutputControl.SetOutputPowerLimitWattsReq
---@field OutputPowerLimitWatts integer
local TSetOutputPowerLimitWattsReq = {}
TSetOutputPowerLimitWattsReq.__index = TSetOutputPowerLimitWattsReq
TSetOutputPowerLimitWattsReq.group = {}

local function TSetOutputPowerLimitWattsReq_from_obj(obj)
    return setmetatable(obj, TSetOutputPowerLimitWattsReq)
end

function TSetOutputPowerLimitWattsReq.new(OutputPowerLimitWatts)
    return TSetOutputPowerLimitWattsReq_from_obj({OutputPowerLimitWatts = OutputPowerLimitWatts})
end
---@param obj OutputControl.SetOutputPowerLimitWattsReq
function TSetOutputPowerLimitWattsReq:init_from_obj(obj)
    self.OutputPowerLimitWatts = obj.OutputPowerLimitWatts
end

function TSetOutputPowerLimitWattsReq:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSetOutputPowerLimitWattsReq.group)
end

TSetOutputPowerLimitWattsReq.from_obj = TSetOutputPowerLimitWattsReq_from_obj

TSetOutputPowerLimitWattsReq.proto_property = {'OutputPowerLimitWatts'}

TSetOutputPowerLimitWattsReq.default = {0}

TSetOutputPowerLimitWattsReq.struct = {{name = 'OutputPowerLimitWatts', is_array = false, struct = nil}}

function TSetOutputPowerLimitWattsReq:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'OutputPowerLimitWatts', self.OutputPowerLimitWatts, 'uint32', false, errs, need_convert)

    TSetOutputPowerLimitWattsReq:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSetOutputPowerLimitWattsReq.proto_property, errs, need_convert)
    return self
end

function TSetOutputPowerLimitWattsReq:unpack(_)
    return self.OutputPowerLimitWatts
end

OutputControl.SetOutputPowerLimitWattsReq = TSetOutputPowerLimitWattsReq

OutputControl.interface = mdb.register_interface('bmc.kepler.Chassis.PowerSubsystem.PowerSupply.OutputControl', {
    OutputPowerLimitWatts = {'u', {}, true, nil},
    OutputVoltageAdjustmentEnabled = {'b', {'EMIT_CHANGE'}, true, nil},
    TargetOutputVoltage = {'d', {'EMIT_CHANGE'}, true, nil}
}, {
    SetOutputPowerLimitWatts = {'a{ss}u', '', TSetOutputPowerLimitWattsReq, TSetOutputPowerLimitWattsRsp},
    SetOutputVoltageAdjustmentEnabled = {
        'a{ss}b', '', TSetOutputVoltageAdjustmentEnabledReq, TSetOutputVoltageAdjustmentEnabledRsp
    },
    SetTargetOutputVoltage = {'a{ss}d', '', TSetTargetOutputVoltageReq, TSetTargetOutputVoltageRsp}
}, {})

return OutputControl
