-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local c_object = require 'mc.orm.object'

local psu_slot_manager = c_object('PsuSlot')

function psu_slot_manager:ctor()
    self.ps_id = self.SlotNumber
end

function psu_slot_manager:set(...)
    return self.PowerSupply.methods.SetReg(...)
end

function psu_slot_manager:get(...)
    return self.PowerSupply.methods.GetReg(...)
end

function psu_slot_manager.create_mdb_object()
end

function psu_slot_manager:init()
    self:connect_signal(self.on_add_object_complete, function()
    end)
    psu_slot_manager.super.init(self)
end

return psu_slot_manager