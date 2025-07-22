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

local MPowerConfiguration = {}

---@class MPowerConfiguration.MinAllowedPSUCount4Upgrade
---@field MinAllowedPSUCount4Upgrade integer
local TMinAllowedPSUCount4Upgrade = {}
TMinAllowedPSUCount4Upgrade.__index = TMinAllowedPSUCount4Upgrade
TMinAllowedPSUCount4Upgrade.group = {}

local function TMinAllowedPSUCount4Upgrade_from_obj(obj)
    return setmetatable(obj, TMinAllowedPSUCount4Upgrade)
end

function TMinAllowedPSUCount4Upgrade.new(MinAllowedPSUCount4Upgrade)
    return TMinAllowedPSUCount4Upgrade_from_obj({MinAllowedPSUCount4Upgrade = MinAllowedPSUCount4Upgrade or 255})
end
---@param obj MPowerConfiguration.MinAllowedPSUCount4Upgrade
function TMinAllowedPSUCount4Upgrade:init_from_obj(obj)
    self.MinAllowedPSUCount4Upgrade = obj.MinAllowedPSUCount4Upgrade or 255
end

function TMinAllowedPSUCount4Upgrade:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TMinAllowedPSUCount4Upgrade.group)
end

TMinAllowedPSUCount4Upgrade.from_obj = TMinAllowedPSUCount4Upgrade_from_obj

TMinAllowedPSUCount4Upgrade.proto_property = {'MinAllowedPSUCount4Upgrade'}

TMinAllowedPSUCount4Upgrade.default = {0}

TMinAllowedPSUCount4Upgrade.struct = {{name = 'MinAllowedPSUCount4Upgrade', is_array = false, struct = nil}}

function TMinAllowedPSUCount4Upgrade:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'MinAllowedPSUCount4Upgrade', self.MinAllowedPSUCount4Upgrade, 'uint8', false, errs,
        need_convert)

    TMinAllowedPSUCount4Upgrade:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TMinAllowedPSUCount4Upgrade.proto_property, errs, need_convert)
    return self
end

function TMinAllowedPSUCount4Upgrade:unpack(_)
    return self.MinAllowedPSUCount4Upgrade
end

MPowerConfiguration.MinAllowedPSUCount4Upgrade = TMinAllowedPSUCount4Upgrade

---@class MPowerConfiguration.Id
---@field Id integer
local TId = {}
TId.__index = TId
TId.group = {}

local function TId_from_obj(obj)
    return setmetatable(obj, TId)
end

function TId.new(Id)
    return TId_from_obj({Id = Id or 1})
end
---@param obj MPowerConfiguration.Id
function TId:init_from_obj(obj)
    self.Id = obj.Id or 1
end

function TId:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TId.group)
end

TId.from_obj = TId_from_obj

TId.proto_property = {'Id'}

TId.default = {0}

TId.struct = {{name = 'Id', is_array = false, struct = nil}}

function TId:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Required(prefix .. 'Id', self.Id, 'uint8', false, errs, need_convert)

    TId:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TId.proto_property, errs, need_convert)
    return self
end

function TId:unpack(_)
    return self.Id
end

MPowerConfiguration.Id = TId

---@class MPowerConfiguration.SinglePsuSupport
---@field SinglePsuSupport integer
local TSinglePsuSupport = {}
TSinglePsuSupport.__index = TSinglePsuSupport
TSinglePsuSupport.group = {}

local function TSinglePsuSupport_from_obj(obj)
    return setmetatable(obj, TSinglePsuSupport)
end

function TSinglePsuSupport.new(SinglePsuSupport)
    return TSinglePsuSupport_from_obj({SinglePsuSupport = SinglePsuSupport or 0})
end
---@param obj MPowerConfiguration.SinglePsuSupport
function TSinglePsuSupport:init_from_obj(obj)
    self.SinglePsuSupport = obj.SinglePsuSupport or 0
end

function TSinglePsuSupport:remove_error_props(errs, obj)
    utils.remove_obj_error_property(obj, errs, TSinglePsuSupport.group)
end

TSinglePsuSupport.from_obj = TSinglePsuSupport_from_obj

TSinglePsuSupport.proto_property = {'SinglePsuSupport'}

TSinglePsuSupport.default = {0}

TSinglePsuSupport.struct = {{name = 'SinglePsuSupport', is_array = false, struct = nil}}

function TSinglePsuSupport:validate(prefix, errs, need_convert)
    prefix = prefix or ''

    validate.Optional(prefix .. 'SinglePsuSupport', self.SinglePsuSupport, 'uint8', false, errs, need_convert)

    TSinglePsuSupport:remove_error_props(errs, self)
    validate.CheckUnknowProperty(self, TSinglePsuSupport.proto_property, errs, need_convert)
    return self
end

function TSinglePsuSupport:unpack(_)
    return self.SinglePsuSupport
end

MPowerConfiguration.SinglePsuSupport = TSinglePsuSupport

return MPowerConfiguration
