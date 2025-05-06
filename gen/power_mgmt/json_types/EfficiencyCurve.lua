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

local EfficiencyCurve = {}

---@class EfficiencyCurve.EfficiencyCurveObject
---@field key integer
---@field value number
local TEfficiencyCurveObject = {}
TEfficiencyCurveObject.__index = TEfficiencyCurveObject
TEfficiencyCurveObject.group = {}

local function TEfficiencyCurveObject_from_obj(obj)
    return setmetatable(obj, TEfficiencyCurveObject)
end

function TEfficiencyCurveObject.new(dict)
    return TEfficiencyCurveObject_from_obj(dict)
end

---@param obj EfficiencyCurve.EfficiencyCurveObject
function TEfficiencyCurveObject:init_from_obj(obj)
    self = obj
end

function TEfficiencyCurveObject:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TEfficiencyCurveObject.group)
end

TEfficiencyCurveObject.from_obj = TEfficiencyCurveObject_from_obj

TEfficiencyCurveObject.proto_property = {}

TEfficiencyCurveObject.default = {}

TEfficiencyCurveObject.struct = {}

function TEfficiencyCurveObject:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    for k, v in pairs(self) do

        validate.Optional(prefix .. 'key', k, 'uint8', false, errs, need_convert)

        validate.Optional(prefix .. 'value', v, 'double', false, errs, need_convert)

    end

    TEfficiencyCurveObject:remove_error_props(errs, self)
    return self
end

function TEfficiencyCurveObject:unpack(_)
    return self
end

EfficiencyCurve.EfficiencyCurveObject = TEfficiencyCurveObject

---@class EfficiencyCurve.EfficiencyCurve
---@field EfficiencyCurve EfficiencyCurve.EfficiencyCurveObject
local TEfficiencyCurve = {}
TEfficiencyCurve.__index = TEfficiencyCurve
TEfficiencyCurve.group = {}

local function TEfficiencyCurve_from_obj(obj)
    return setmetatable(obj, TEfficiencyCurve)
end

function TEfficiencyCurve.new(EfficiencyCurve)
    return TEfficiencyCurve_from_obj({EfficiencyCurve = EfficiencyCurve})
end
---@param obj EfficiencyCurve.EfficiencyCurve
function TEfficiencyCurve:init_from_obj(obj)
    self.EfficiencyCurve = obj.EfficiencyCurve
end

function TEfficiencyCurve:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TEfficiencyCurve.group)
end

TEfficiencyCurve.from_obj = TEfficiencyCurve_from_obj

TEfficiencyCurve.proto_property = {'EfficiencyCurve'}

TEfficiencyCurve.default = {EfficiencyCurve.EfficiencyCurveObject.default}

TEfficiencyCurve.struct = {
    {name = 'EfficiencyCurve', is_array = false, struct = EfficiencyCurve.EfficiencyCurveObject.struct}
}

function TEfficiencyCurve:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    EfficiencyCurve.EfficiencyCurveObject.new(self.EfficiencyCurve):validate(prefix, errs, need_convert)

    TEfficiencyCurve:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TEfficiencyCurve.proto_property, errs, need_convert)
    return self
end

function TEfficiencyCurve:unpack(_)
    return self.EfficiencyCurve
end

EfficiencyCurve.EfficiencyCurve = TEfficiencyCurve

EfficiencyCurve.interface = mdb.register_interface('bmc.kepler.Systems.PowerMgmt.OnePower.EfficiencyCurve',
    {EfficiencyCurve = {'a{yd}', {'CONST'}, true, nil, false}}, {}, {})

return EfficiencyCurve
