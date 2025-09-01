-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local log = require 'mc.logging'
local singleton = require 'mc.singleton'
local class = require 'mc.class'

local power_supplies_service = class()

function power_supplies_service:ctor(db)
    self.db = db
end

function power_supplies_service:init()
    self:init_db()
end

function power_supplies_service:init_db()
    local db_data = self:get_retransfer_delay_seconds()
    if not db_data then
        log:notice('Initializing the PowerSupplies database')
        self:set_retransfer_delay_seconds(1800)
        log:notice('Initializing the PowerSupplies database')
    end
end

function power_supplies_service:get_retransfer_delay_seconds()
    local db_data = self.db:select(self.db.PowerSupplies):first()
    return db_data.RetransferDelaySeconds
end

function power_supplies_service:set_retransfer_delay_seconds(value)
    self.db.PowerSupplies(
        {
            Id = 1,
            RetransferDelaySeconds = value
        }
    ):save()
end

return singleton(power_supplies_service)