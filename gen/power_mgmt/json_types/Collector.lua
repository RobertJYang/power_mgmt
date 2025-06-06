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

local Collector = {}

---@class Collector.GetRegisterValueRsp
---@field OutputData integer[]
local TGetRegisterValueRsp = {}
TGetRegisterValueRsp.__index = TGetRegisterValueRsp
TGetRegisterValueRsp.group = {}

local function TGetRegisterValueRsp_from_obj(obj)
    return setmetatable(obj, TGetRegisterValueRsp)
end

function TGetRegisterValueRsp.new(OutputData)
    return TGetRegisterValueRsp_from_obj({OutputData = OutputData})
end
---@param obj Collector.GetRegisterValueRsp
function TGetRegisterValueRsp:init_from_obj(obj)
    self.OutputData = obj.OutputData
end

function TGetRegisterValueRsp:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TGetRegisterValueRsp.group)
end

TGetRegisterValueRsp.from_obj = TGetRegisterValueRsp_from_obj

TGetRegisterValueRsp.proto_property = {'OutputData'}

TGetRegisterValueRsp.default = {{}}

TGetRegisterValueRsp.struct = {{name = 'OutputData', is_array = true, struct = nil}}

function TGetRegisterValueRsp:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.OptionalArray(prefix .. 'OutputData', self.OutputData, 'uint8', false, errs, need_convert)

    TGetRegisterValueRsp:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TGetRegisterValueRsp.proto_property, errs, need_convert)
    return self
end

function TGetRegisterValueRsp:unpack(_)
    return self.OutputData
end

Collector.GetRegisterValueRsp = TGetRegisterValueRsp

---@class Collector.GetRegisterValueReq
---@field Cmd integer
---@field Length integer
local TGetRegisterValueReq = {}
TGetRegisterValueReq.__index = TGetRegisterValueReq
TGetRegisterValueReq.group = {}

local function TGetRegisterValueReq_from_obj(obj)
    return setmetatable(obj, TGetRegisterValueReq)
end

function TGetRegisterValueReq.new(Cmd, Length)
    return TGetRegisterValueReq_from_obj({Cmd = Cmd, Length = Length})
end
---@param obj Collector.GetRegisterValueReq
function TGetRegisterValueReq:init_from_obj(obj)
    self.Cmd = obj.Cmd
    self.Length = obj.Length
end

function TGetRegisterValueReq:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TGetRegisterValueReq.group)
end

TGetRegisterValueReq.from_obj = TGetRegisterValueReq_from_obj

TGetRegisterValueReq.proto_property = {'Cmd', 'Length'}

TGetRegisterValueReq.default = {0, 0}

TGetRegisterValueReq.descriptions = {[=[Power supply register address.]=], [=[Read length.]=]}

TGetRegisterValueReq.struct = {
    {name = 'Cmd', is_array = false, struct = nil}, {name = 'Length', is_array = false, struct = nil}
}

function TGetRegisterValueReq:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'Cmd', self.Cmd, 'uint32', false, errs, need_convert)
    validate.Optional(prefix .. 'Length', self.Length, 'uint32', false, errs, need_convert)

    TGetRegisterValueReq:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TGetRegisterValueReq.proto_property, errs, need_convert)
    return self
end

function TGetRegisterValueReq:unpack(_)
    return self.Cmd, self.Length
end

Collector.GetRegisterValueReq = TGetRegisterValueReq

---@class Collector.GetActualFanSpeedRsp
---@field FanSpeed integer
local TGetActualFanSpeedRsp = {}
TGetActualFanSpeedRsp.__index = TGetActualFanSpeedRsp
TGetActualFanSpeedRsp.group = {}

local function TGetActualFanSpeedRsp_from_obj(obj)
    return setmetatable(obj, TGetActualFanSpeedRsp)
end

function TGetActualFanSpeedRsp.new(FanSpeed)
    return TGetActualFanSpeedRsp_from_obj({FanSpeed = FanSpeed})
end
---@param obj Collector.GetActualFanSpeedRsp
function TGetActualFanSpeedRsp:init_from_obj(obj)
    self.FanSpeed = obj.FanSpeed
end

function TGetActualFanSpeedRsp:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TGetActualFanSpeedRsp.group)
end

TGetActualFanSpeedRsp.from_obj = TGetActualFanSpeedRsp_from_obj

TGetActualFanSpeedRsp.proto_property = {'FanSpeed'}

TGetActualFanSpeedRsp.default = {0}

TGetActualFanSpeedRsp.struct = {{name = 'FanSpeed', is_array = false, struct = nil}}

function TGetActualFanSpeedRsp:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'FanSpeed', self.FanSpeed, 'uint16', false, errs, need_convert)

    TGetActualFanSpeedRsp:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TGetActualFanSpeedRsp.proto_property, errs, need_convert)
    return self
end

function TGetActualFanSpeedRsp:unpack(_)
    return self.FanSpeed
end

Collector.GetActualFanSpeedRsp = TGetActualFanSpeedRsp

---@class Collector.GetActualFanSpeedReq
local TGetActualFanSpeedReq = {}
TGetActualFanSpeedReq.__index = TGetActualFanSpeedReq
TGetActualFanSpeedReq.group = {}

local function TGetActualFanSpeedReq_from_obj(obj)
    return setmetatable(obj, TGetActualFanSpeedReq)
end

function TGetActualFanSpeedReq.new()
    return TGetActualFanSpeedReq_from_obj({})
end
---@param obj Collector.GetActualFanSpeedReq
function TGetActualFanSpeedReq:init_from_obj(obj)

end

function TGetActualFanSpeedReq:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TGetActualFanSpeedReq.group)
end

TGetActualFanSpeedReq.from_obj = TGetActualFanSpeedReq_from_obj

TGetActualFanSpeedReq.proto_property = {}

TGetActualFanSpeedReq.default = {}

TGetActualFanSpeedReq.struct = {}

function TGetActualFanSpeedReq:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    TGetActualFanSpeedReq:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TGetActualFanSpeedReq.proto_property, errs, need_convert)
    return self
end

function TGetActualFanSpeedReq:unpack(_)
end

Collector.GetActualFanSpeedReq = TGetActualFanSpeedReq

Collector.interface = mdb.register_interface('bmc.kepler.Release.OnePower.Collector', {}, {
    GetActualFanSpeed = {'a{ss}', 'q', TGetActualFanSpeedReq, TGetActualFanSpeedRsp, [=[Query the power fan speed.]=]},
    GetRegisterValue = {
        'a{ss}uu', 'ay', TGetRegisterValueReq, TGetRegisterValueRsp, [=[Query power register information.]=]
    }
}, {})

return Collector
