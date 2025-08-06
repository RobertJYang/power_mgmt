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

local BMC = {}

---@class BMC.PackageName
---@field PackageName string
local TPackageName = {}
TPackageName.__index = TPackageName
TPackageName.group = {}

local function TPackageName_from_obj(obj)
    return setmetatable(obj, TPackageName)
end

function TPackageName.new(PackageName)
    return TPackageName_from_obj({PackageName = PackageName})
end
---@param obj BMC.PackageName
function TPackageName:init_from_obj(obj)
    self.PackageName = obj.PackageName
end

function TPackageName:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TPackageName.group)
end

TPackageName.from_obj = TPackageName_from_obj

TPackageName.proto_property = {'PackageName'}

TPackageName.default = {''}

TPackageName.struct = {{name = 'PackageName', is_array = false, struct = nil}}

function TPackageName:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'PackageName', self.PackageName, 'string', true, errs, need_convert)

    TPackageName:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TPackageName.proto_property, errs, need_convert)
    return self
end

function TPackageName:unpack(_)
    return self.PackageName
end

BMC.PackageName = TPackageName

---@class BMC.SoftwareType
---@field SoftwareType integer
local TSoftwareType = {}
TSoftwareType.__index = TSoftwareType
TSoftwareType.group = {}

local function TSoftwareType_from_obj(obj)
    return setmetatable(obj, TSoftwareType)
end

function TSoftwareType.new(SoftwareType)
    return TSoftwareType_from_obj({SoftwareType = SoftwareType})
end
---@param obj BMC.SoftwareType
function TSoftwareType:init_from_obj(obj)
    self.SoftwareType = obj.SoftwareType
end

function TSoftwareType:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSoftwareType.group)
end

TSoftwareType.from_obj = TSoftwareType_from_obj

TSoftwareType.proto_property = {'SoftwareType'}

TSoftwareType.default = {0}

TSoftwareType.struct = {{name = 'SoftwareType', is_array = false, struct = nil}}

function TSoftwareType:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'SoftwareType', self.SoftwareType, 'uint8', true, errs, need_convert)

    TSoftwareType:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSoftwareType.proto_property, errs, need_convert)
    return self
end

function TSoftwareType:unpack(_)
    return self.SoftwareType
end

BMC.SoftwareType = TSoftwareType

---@class BMC.SoftwareName
---@field SoftwareName string
local TSoftwareName = {}
TSoftwareName.__index = TSoftwareName
TSoftwareName.group = {}

local function TSoftwareName_from_obj(obj)
    return setmetatable(obj, TSoftwareName)
end

function TSoftwareName.new(SoftwareName)
    return TSoftwareName_from_obj({SoftwareName = SoftwareName})
end
---@param obj BMC.SoftwareName
function TSoftwareName:init_from_obj(obj)
    self.SoftwareName = obj.SoftwareName
end

function TSoftwareName:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSoftwareName.group)
end

TSoftwareName.from_obj = TSoftwareName_from_obj

TSoftwareName.proto_property = {'SoftwareName'}

TSoftwareName.default = {''}

TSoftwareName.struct = {{name = 'SoftwareName', is_array = false, struct = nil}}

function TSoftwareName:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'SoftwareName', self.SoftwareName, 'string', false, errs, need_convert)

    TSoftwareName:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSoftwareName.proto_property, errs, need_convert)
    return self
end

function TSoftwareName:unpack(_)
    return self.SoftwareName
end

BMC.SoftwareName = TSoftwareName

BMC.interface = mdb.register_interface('bmc.kepler.Managers.BMC', {
    SoftwareName = {'s', nil, false, nil, false},
    SoftwareType = {'y', nil, true, nil, false},
    PackageName = {'s', nil, true, nil, false}
}, {}, {})

return BMC
