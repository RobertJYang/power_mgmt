-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.


local log = require 'mc.logging'
local ctx = require 'mc.context'
local bs = require 'mc.bitstring'
local skynet = require 'skynet'
local utils_vos = require 'utils.vos'
local utils = require 'power_mgmt_utils'
local enums = require 'macros.power_mgmt_enums'
local crc16 = require 'mc.crc16'
local upgrade = require 'device_tree.adapters.power_mgmt.protocol.upgrade.canbus_upgrade'
local fw_def = require 'device_tree.adapters.power_mgmt.protocol.upgrade.fw_def'
local class = require 'mc.class'
local file_sec = require 'utils.file'
local canbus_base = require 'device_tree.adapters.power_mgmt.protocol.canbus'
local canbus = class(canbus_base)

local E_OK = nil -- 函数执行成功返回nil
local E_FAILED = '' -- 空错误信息
local NO_OPERATION<const> = 0
local UNLOCK<const> = 1
local NO_LATCH<const> = 0
local LATCH<const> = 1
local VOLTAGE_UPPER_LIMIT<const> = 54.5
local VOLTAGE_LOWER_LIMIT<const> = 54.5

--cabbus的协议信息
canbus.protocol = {
    CANBUS_FRAME_DATA_SIZE = 8, --canbus协议一帧内容8byte
    CANBUS_BASIC_INFO_SIZE = 10,  --0x50的消息长度
    CANBUS_QUERY_DATA_SIZE = 17, --0X40的消息长度
    CANBUS_BLACK_BOX_FRAME_SIZE = 0x15, --黑匣子一帧的长度
    CANBUS_BLACK_START_ADDR = 2, --黑匣子内容起始地址，从黑匣子读出来内容后有效内容的起始地址
}

function canbus:canbus_set_firmware_version(query_data)
    --canbus协议电源DC的版本号位于0x5命令字的byte4~byte5,byte4是第5个字节，前面解析时候已经将前面两个特征值去掉，所以起始地址是3
    local version = query_data[5].data:sub(3, 4)
    local ver_dc = self:can_data_swap_16(string.unpack('H', version))
    --canbus协议电源PFC的版本号位于0x5命令字的byte6~byte7
    version = query_data[5].data:sub(5, 6)
    local ver_pfc = self:can_data_swap_16(string.unpack('H', version))
    --canbus协议电源turbo模组的版本号位于0x220命令字的byte4~byte5
    version = query_data[9].data:sub(3, 4)
    local ver_turbo_model = self:can_data_swap_16(string.unpack('H', version))
    --canbus协议电源can的版本号位于0x220命令字的byte6~byte7
    version = query_data[9].data:sub(5, 6)
    local ver_can = self:can_data_swap_16(string.unpack('H', version))
    --canbus协议电源turbo采样芯片的版本号位于0x51d命令字的byte2~byte3
    version = query_data[10].data:sub(1, 2)
    local ver_turbo_chip = self:can_data_swap_16(string.unpack('H', version))
    local version_format = string.format('DC:%02x PFC:%02x TURBO_MODEL:%02x CAN:%02x TURBO_CHIP:%02x',
                                                ver_dc, ver_pfc, ver_turbo_model, ver_can, ver_turbo_chip)
    self.canbusinfo['FirmwareVersion'] = version_format
    log:info('refresh_canbus_device_version_systime successed, psid %d, FirmwareVersion %s',
                                                                self.ps_id, self.canbusinfo['FirmwareVersion'])
end

function canbus:canbus_get_property_info()
    --[[  
        根据能源提供的PSU软件通信协议，canbus 0x40 批量查询数据，返回格式如下：
        解析时需严格按照返回顺序，扩展时建议在最后追加：
        模块总运行时间
        电源模块的供电类型
        输入功率
        输入频率
        输入电流
        直流输出功率
        直流输出电压测量值
        输出实际限流点
        相位号&综合输入电压
        出风口温度
        电源进风口环境温度
        输出电流显示值
        模块当前告警/状态
        A路输入电压
        B路输入电压
        Turbo电容电压(Moni)
        模块预告警信息
    --]]
    local property_tpsu_info = {
        [0x010E] = {'TotalRunningHours',       'int',    1   },
        [0x012F] = {'PowerSupplyType',         'char',   255 },
        [0x0170] = {'InputPowerWatts',         'double', 1024},
        [0x0171] = {'InputFrequencyHz',        'double', 1024},
        [0x0172] = {'InputCurrentAmps',        'double', 1024},
        [0x0173] = {'OutputPowerWatts',        'double', 1024},
        [0x0175] = {'OutputVoltage',           'int',    1024},
        [0x0176] = {'OutputThrottling',        'double', 1024},
        [0x0178] = {'InputVoltage',            'int',    1024},
        [0x017F] = {'InnerTemperatureCelsius','double',  1024},
        [0x0180] = {'InletTemperatureCelsius', 'double', 1024},
        [0x0182] = {'OutputCurrentAmps',       'double', 1024},
        [0x0183] = {'AlarmStatus',             'int',    1   },
        [0x019c] = {'AInputVoltage',           'double', 1024},
        [0x019d] = {'BInputVoltage',           'double', 1024},
        [0x0510] = {'TruboMoni',               'double', 1024},
        [0x0520] = {'PreAlarmStatus',          'int',    1   }
    }
    return property_tpsu_info
end

-- 写psu风扇转速，单位r/min
function canbus:set_psu_fan_speed_rpm(speed_rpm)
    local speed = self:can_data_swap_16(speed_rpm)
    local canbus_req_data = string.pack('H', speed) .. string.rep(string.char(0), 4)
    local ok, recv_data = pcall(self.set_signal_data, self, self.cmd.CANBUS_CMD_PSU_SET_FAN_SPEED, canbus_req_data)
    if not ok or recv_data == nil then
        log:error('set_psu_fan_speed_rpm failed, psid: %d, error info: %s', self.ps_id, recv_data)
        error('set psu fan speed rpm failed')
    end
end

function canbus:get_psu_fan_speed_rpm()
    local canbus_sigid = canbus.cmd.CANBUS_CMD_PSU_SET_FAN_SPEED
    local data = self:get_signal_data(canbus_sigid)
    if not data then
        log:error('get_psu_fan_speed_rpm, psid %d', self.ps_id)
        return 0
    end
    return self:can_data_swap_16(string.unpack('H', data:sub(1, 2)))
end

function canbus:set_psu_lockout_protection(lock_status)
    if lock_status ~= UNLOCK and lock_status ~= NO_OPERATION then
        log:error('Invalid lock status: %s', lock_status)
        error('Invalid lock status')
    end
    local canbus_req_data = string.char(0) .. string.char(lock_status) .. string.rep(string.char(0), 4)
    local ok, recv_data = pcall(self.set_signal_data, self, self.cmd.CANBUS_CMD_SET_LOCKOUT_PROTECTION,
        canbus_req_data)
    if not ok or recv_data == nil then
        log:error('set psu lockout protection(%s) failed, psid: %s, error info: %s', lock_status, self.ps_id, recv_data)
        error('set psu lockout protection failed')
    end
end

local POWER_DEEP_SLEEP_MODE <const> = 'DeepSleep'
local POWER_NORMAL_MODE <const> = 'Normal'
-- set_sleep_mode 设置单个电源睡眠模式
function canbus:set_sleep_mode(sleep_mode)
    local control
    if sleep_mode == POWER_DEEP_SLEEP_MODE then
        log:notice('Power Mode will change to DeepSleep')
        control = 0x55
    elseif sleep_mode == POWER_NORMAL_MODE then
        log:notice('Power will change to Normal')
        control = 0xaa
    end
    local canbus_req_data = string.char(0) .. string.char(control) .. string.rep(string.char(0), 4)
    local ok, recv_data = pcall(self.set_signal_data, self, self.cmd.CANBUS_CMD_SET_SLEEP_MODE, canbus_req_data)
    if not ok or recv_data == nil then
        log:error('set_sleep_mode failed, psid: %d, error info: %s', self.ps_id, recv_data)
        error('set sleep mode failed')
    end
end

local POWER_ACTIVE_MODE <const> = 0 -- 主用模式
local POWER_STANDBY_MODE <const> = 1 -- 备用模式
function canbus:set_power_mode(mode)
    local control
    if mode == POWER_ACTIVE_MODE then
        log:notice('Power%d will change to active mode', self.ps_id)
        control = 0x55
    elseif mode == POWER_STANDBY_MODE then
        log:notice('Power%d will change to standby mode', self.ps_id)
        control = 0xaa
    end
    local canbus_req_data = string.char(0) .. string.char(control) .. string.rep(string.char(0), 4)
    local ok, recv_data = pcall(self.set_signal_data, self, self.cmd.CANBUS_CMD_SWITCH_MS, canbus_req_data)
    if not ok or recv_data == nil then
        -- 两路输入带载能力不相同时，电源不执行切换指令，会失败
        log:error('set_power_mode failed, psid: %d, error info: %s', self.ps_id, recv_data)
        error('set power mode failed')
    end
end

local upgrade_dcdc_file = "PS_DCDC.bin"
local upgrade_pfc_file = "PS_PFC.bin"
local upgrade_turbo_file = "PS_TURBO.bin"
local upgrade_turbo_sample_file = "PS_TURBOSAMPLE.bin"
local upgrade_hd_file = "PS_HD.bin"
local upgrade_zy_file = "PS_ZY.bin"
local canbus_upgrade_tpsu_bin_table = {
    CANBUS_UPGRADE_DCDC_BIN    =  upgrade_dcdc_file,
    CANBUS_UPGRADE_PFC_BIN     =  upgrade_pfc_file,
    CANBUS_UPGRADE_TURBO_BIN     =  upgrade_turbo_file,
    CANBUS_UPGRADE_TURBO_SAMPLE_BIN    =  upgrade_turbo_sample_file,
    CANBUS_UPGRADE_HD_BIN     =  upgrade_hd_file,
    CANBUS_UPGRADE_ZY_BIN     =  upgrade_zy_file,
}
function canbus:canbus_get_upgrade_num()
    local bin_count = 0
    for _ in pairs(canbus_upgrade_tpsu_bin_table) do 
        bin_count = bin_count + 1 
    end
    return bin_count
end

function canbus:canbus_get_upgrade_bin_table()
    return canbus_upgrade_tpsu_bin_table
end

function canbus:canbus_get_factory_type()
    local canbus_sigid = canbus.cmd.CANBUS_CMD_MODULE_FETURES
    local data = self:get_signal_data(canbus_sigid)
    if not data then
        log:error('canbus_get_factory_type failed, psid %d', self.ps_id)
        return E_FAILED, -1
    end
    --40-43为多元化场景bit域
    local version1 = data:sub(6, 6)
    local ver2 = self:can_data_swap_16(string.unpack('B', version1))
    return E_OK, (ver2 & 0xf)
end

function canbus:canbus_upload_file_check(file_path, filename)
    local res = file_sec.check_real_path_s(file_path)
    if res ~= 0 then
        log:error('check_real_path_s failed, filename:%s', filename)
        return E_FAILED
    end
    local ok, version = self:canbus_get_factory_type()
    if (filename == upgrade_zy_file) and ((ok == E_FAILED) or (version == 0)) then --版本为0是hd或者获取不到版本，zy不加载
        log:notice('filename:%s not need to load, version is %d', filename, version)
        return E_FAILED
    end
    if (filename == upgrade_hd_file) and ((ok == E_FAILED) or (version == 1)) then
        log:notice('filename:%s not need to load, version is %d', filename, version)
        return E_FAILED
    end
    return E_OK
end

function canbus:canbus_get_powerSupplyChannel()
    local canbus_sigid = canbus.cmd.CANBUS_CMD_PSU_GET_SUPPLYCHANNEL
    local data = self:get_signal_data(canbus_sigid)
    if not data then
        log:error('canbus get powerSupplyChannel fail, psid %d', self.ps_id)
        self.canbusinfo['PowerSupplyChannel'] = 0 --获取失败默认为主线路
        return
    end
    local channel = string.unpack('B', data:sub(2, 2)) --1byte位于第2个位置
    self.canbusinfo['PowerSupplyChannel'] = channel
    log:info('refresh_canbus_device_version_systime successed, psid %d, PowerSupplyChannel %s',
    self.ps_id, self.canbusinfo['PowerSupplyChannel'])
    return
end

local power_latch_num = 0
function canbus:set_power_latch()
    local cmd = self.cmd.CMD_QUERY
    local canbus_sigid = canbus.cmd.CANBUS_CMD_SET_POWER_LATCH
    power_latch_num = power_latch_num + 1 --功率锁存需要下发锁存index
    if power_latch_num > 1000 then
        power_latch_num = 1
    end
    local canbus_req_data = string.pack('H', power_latch_num) .. string.rep(string.char(0), 4)
    self:canbus_broadcast_cmd(canbus_sigid, canbus_req_data, cmd)
end

function canbus:set_alarm_latch(switch_status)
    if switch_status ~= LATCH and switch_status ~= NO_LATCH then
        log:error('invalid switch status: %s', switch_status)
        error('invalid switch status')
    end
    local canbus_req_data = string.char(0) .. string.char(switch_status) .. string.rep(string.char(0), 4)
    local ok, recv_data = pcall(self.set_signal_data, self, self.cmd.CANBUS_CMD_SET_ALARM_LATCH,
        canbus_req_data)
    if not ok or recv_data == nil then
        log:error('set alarm latch(%s) failed, psid: %s, error info: %s', switch_status, self.ps_id, recv_data)
        error('set alarm latch failed')
    end
end

function canbus:get_output_voltage_set_value()
    local data = self:get_signal_data(canbus.cmd.CANBUS_CMD_SET_PSU_VOLTAGE)
    if not data then
        log:error('get output voltage set value failed, psid %s', self.ps_id)
        return
    end
    local voltage = string.unpack('>I4', data:sub(3, #data))
    if not voltage then
        log:error('parsing output voltage set value failed, psid %s', self.ps_id)
        return
    end
    log:notice('get output voltage set value(%s) successfully, psid %s', voltage / 1024, self.ps_id)
    return voltage / 1024
end

function canbus:set_output_voltage(voltage)
    if voltage < VOLTAGE_LOWER_LIMIT and voltage > VOLTAGE_UPPER_LIMIT then
        log:error('invalid output voltage: %s, voltage lower limit: %s, voltage upper limit: %s', voltage,
            VOLTAGE_LOWER_LIMIT, VOLTAGE_UPPER_LIMIT)
        error('invalid output voltage')
    end
    local canbus_req_data = string.rep(string.char(0), 2) .. string.pack('>I4', math.floor(voltage * 1024 + 0.5))
    local ok, recv_data = pcall(self.set_signal_data, self, self.cmd.CANBUS_CMD_SET_PSU_VOLTAGE,
        canbus_req_data)
    if not ok or recv_data == nil then
        log:error('set output voltage(%s) failed, psid: %s, error info: %s', voltage, self.ps_id, recv_data)
        error('set output voltage failed')
    end
    log:notice('set output voltage(%s) successfully, psid: %s', voltage, self.ps_id)
end

return canbus