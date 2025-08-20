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

---@class Capacitor.HardwareVersion
---@field HardwareVersion string
local THardwareVersion = {}
THardwareVersion.__index = THardwareVersion
THardwareVersion.group = {}

local function THardwareVersion_from_obj(obj)
    return setmetatable(obj, THardwareVersion)
end

function THardwareVersion.new(HardwareVersion)
    return THardwareVersion_from_obj({HardwareVersion = HardwareVersion or [=[255]=]})
end
---@param obj Capacitor.HardwareVersion
function THardwareVersion:init_from_obj(obj)
    self.HardwareVersion = obj.HardwareVersion or [=[255]=]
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

Capacitor.interface = mdb.register_interface('bmc.kepler.Chassis.PowerSubsystem.Capacitor',
    {HardwareVersion = {'s', {}, true, '255', false}}, {}, {})

return Capacitor
