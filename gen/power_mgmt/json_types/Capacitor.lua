-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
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

local Capacitor = {}

---@class Capacitor.PowerState
---@field PowerState string
local TPowerState = {}
TPowerState.__index = TPowerState
TPowerState.group = {}

local function TPowerState_from_obj(obj)
    return setmetatable(obj, TPowerState)
end

function TPowerState.new(PowerState)
    return TPowerState_from_obj({PowerState = PowerState or [=[N/A]=]})
end
---@param obj Capacitor.PowerState
function TPowerState:init_from_obj(obj)
    self.PowerState = obj.PowerState or [=[N/A]=]
end

function TPowerState:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TPowerState.group)
end

TPowerState.from_obj = TPowerState_from_obj

TPowerState.proto_property = {'PowerState'}

TPowerState.default = {''}

TPowerState.struct = {{name = 'PowerState', is_array = false, struct = nil}}

function TPowerState:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'PowerState', self.PowerState, 'string', true, errs, need_convert)

    if self.PowerState ~= nil then
        validate.Enum(prefix .. 'PowerState', self.PowerState, '', {'On', 'Off', 'N/A'}, errs, need_convert)
    end

    TPowerState:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TPowerState.proto_property, errs, need_convert)
    return self
end

function TPowerState:unpack(_)
    return self.PowerState
end

Capacitor.PowerState = TPowerState

---@class Capacitor.HardwareVersion
---@field HardwareVersion string
local THardwareVersion = {}
THardwareVersion.__index = THardwareVersion
THardwareVersion.group = {}

local function THardwareVersion_from_obj(obj)
    return setmetatable(obj, THardwareVersion)
end

function THardwareVersion.new(HardwareVersion)
    return THardwareVersion_from_obj({HardwareVersion = HardwareVersion})
end
---@param obj Capacitor.HardwareVersion
function THardwareVersion:init_from_obj(obj)
    self.HardwareVersion = obj.HardwareVersion
end

function THardwareVersion:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, THardwareVersion.group)
end

THardwareVersion.from_obj = THardwareVersion_from_obj

THardwareVersion.proto_property = {'HardwareVersion'}

THardwareVersion.default = {''}

THardwareVersion.struct = {{name = 'HardwareVersion', is_array = false, struct = nil}}

function THardwareVersion:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'HardwareVersion', self.HardwareVersion, 'string', true, errs, need_convert)

    THardwareVersion:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, THardwareVersion.proto_property, errs, need_convert)
    return self
end

function THardwareVersion:unpack(_)
    return self.HardwareVersion
end

Capacitor.HardwareVersion = THardwareVersion

---@class Capacitor.ResetRsp
local TResetRsp = {}
TResetRsp.__index = TResetRsp
TResetRsp.group = {}

local function TResetRsp_from_obj(obj)
    return setmetatable(obj, TResetRsp)
end

function TResetRsp.new()
    return TResetRsp_from_obj({})
end
---@param obj Capacitor.ResetRsp
function TResetRsp:init_from_obj(obj)

end

function TResetRsp:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TResetRsp.group)
end

TResetRsp.from_obj = TResetRsp_from_obj

TResetRsp.proto_property = {}

TResetRsp.default = {}

TResetRsp.struct = {}

function TResetRsp:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    TResetRsp:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TResetRsp.proto_property, errs, need_convert)
    return self
end

function TResetRsp:unpack(_)
end

Capacitor.ResetRsp = TResetRsp

---@class Capacitor.ResetReq
---@field ResetType string
local TResetReq = {}
TResetReq.__index = TResetReq
TResetReq.group = {}

local function TResetReq_from_obj(obj)
    return setmetatable(obj, TResetReq)
end

function TResetReq.new(ResetType)
    return TResetReq_from_obj({ResetType = ResetType})
end
---@param obj Capacitor.ResetReq
function TResetReq:init_from_obj(obj)
    self.ResetType = obj.ResetType
end

function TResetReq:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TResetReq.group)
end

TResetReq.from_obj = TResetReq_from_obj

TResetReq.proto_property = {'ResetType'}

TResetReq.default = {''}

TResetReq.struct = {{name = 'ResetType', is_array = false, struct = nil}}

function TResetReq:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'ResetType', self.ResetType, 'string', false, errs, need_convert)

    if self.ResetType ~= nil then
        validate.Enum(prefix .. 'ResetType', self.ResetType, '', {'ForceOff', 'On'}, errs, need_convert)
    end

    TResetReq:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TResetReq.proto_property, errs, need_convert)
    return self
end

function TResetReq:unpack(_)
    return self.ResetType
end

Capacitor.ResetReq = TResetReq

Capacitor.interface = mdb.register_interface('bmc.kepler.Chassis.PowerSubsystem.Capacitor', {
    HardwareVersion = {'s', {}, true, nil, false}, 
    PowerState = {'s', nil, true, 'N/A', false}
}, {Reset = {'a{ss}s', '', TResetReq, TResetRsp}}, {})

return Capacitor
