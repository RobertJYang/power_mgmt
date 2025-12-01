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

local Chassis = {}

Chassis.interface = mdb.register_interface('bmc.kepler.Chassis', {
    Name = {'s', nil, true, nil},
    IntrusionFlag = {'y', nil, true, nil},
    UidButtonPressed = {'y', nil, true, nil},
    UidButtonLongPressed = {'y', nil, true, nil},
    ChassisType = {'y', nil, true, nil},
    Location = {'s', nil, false, nil},
    DeviceSpecication = {'a(syay)', nil, true, nil},
    TopologyConfigId = {'q', {['emitsChangedSignal'] = 'false'}, true, 65535},
    ChassisIdentifier = {'s', {['emitsChangedSignal'] = 'true'}, false, nil}
}, {}, {})

return Chassis
