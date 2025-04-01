-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local Eeprom = require("eeprom")
local offset_width = 2
local size = 1024       -- eeprom 大小
FileName = string.sub(debug.getinfo(1).source, 2, -5)

local eeprom = Eeprom:new(nil, offset_width, size)

function ReadData(tx_buffer, length)
    return eeprom:read(tx_buffer, length, FileName)
end

function WriteData(tx_buffer)
    eeprom:write(tx_buffer, FileName)
end