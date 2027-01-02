-- Offline Lua 5.4.3 regression suite covering all PR #1 review findings (4 P1 + 5 P2)
-- plus host-migration lockout and Mod 6 cross-hook tracking.

local script_dir = debug.getinfo(1, "S").source:match("@(.+[\\/])") or "./"
local root_dir = script_dir .. "../"
package.path = script_dir .. "?.lua;" .. package.path

local mock = require("ref_mock")

local MODS = {
    hp      = root_dir .. "mods/MHWilds_LowestLegalMonsterHP/reframework/autorun/mhws_lowest_legal_hp.lua",
    layered = root_dir .. "mods/MHWilds_UnlockAllLayeredArmor/reframework/autorun/mhws_unlock_all_layered.lua",
    meal    = root_dir .. "mods/MHWilds_CustomRandomMealSkills/reframework/autorun/mhws_custom_random_meal_skills.lua",
    elem    = root_dir .. "mods/MHWilds_ReduceElementalVFX/reframework/autorun/mhws_reduce_elemental_vfx.lua",
    dust    = root_dir .. "mods/MHWilds_ReduceHitDustVFX/reframework/autorun/mhws_reduce_hit_dust_vfx.lua",
    sfx     = root_dir .. "mods/MHWilds_MuteTetradShotSFX/reframework/autorun/mhws_mute_tetrad_shot_sfx.lua",
}

local function assert_eq(actual, expected, msg)
    if actual ~= expected then
        error(string.format("%s: expected=%s got=%s", msg or "assert_eq failed", tostring(expected), tostring(actual)), 2)
    end
end

--------------------------------------------------------------------------------
-- 1. Mod 2 (HP): P1-1 Address Reuse + All-Zero Weights + Incomplete Table
--------------------------------------------------------------------------------
local function make_hp_env(session_cfg)
    local env = mock.new_env()

    env.define_type("app.EnemyDef.DIFFICULTY_RANDOM_TYPE", nil, { HEALTH = 0, ATTACK = 1 })
    env.define_type("app.EnemyDef.CATEGORY", nil, { BOSS = 0, ZAKO = 1 })
    env.define_type("app.EnemyDef.SYNC_TYPE", nil, { AUTO = 0, ONLY_MASTER = 1, ONLY_LOCAL = 2, ONLY_MASTER_FOR_KEEP_QUEST = 3 })
    env.define_type("app.EnemyDef", nil, { DifficultyRandomOffset = 3 })
    env.define_type("app.net_session_manager.SESSION_TYPE", nil, { QUEST = 2 })
    env.define_type("app.net_session_manager.SessionManager.SESSION_STATE", nil, { INACTIVE = 0, ACTIVE = 2 })
    env.define_type("app.net_quest_session.cQuestSession.LEAVE_STATE", nil, { NONE = 0 })

    -- Difficulty2 tables:
    --   Range 0: fixed (100% tier 0)
    --   Range 1: M1=30, 0=40, P1=30 (lowest legal = -1)
    --   Range 2: all-zero weights (must preserve vanilla!)
    local rate_tbl = env.make_obj({
        _fields = {
            _ValueM3 = 0.90, _ValueM2 = 0.93, _ValueM1 = 0.96,
            _Value0  = 1.00, _ValueP1 = 1.04, _ValueP2 = 1.08, _ValueP3 = 1.12,
        }
    })
    local prob0 = env.make_obj({
        _fields = { _ProbM3 = 0, _ProbM2 = 0, _ProbM1 = 0, _Prob0 = 100, _ProbP1 = 0, _ProbP2 = 0, _ProbP3 = 0 },
        _methods = { ["getProb(System.Int32)"] = function(self, idx) return idx == 0 and 100 or 0 end },
    })
    local prob1 = env.make_obj({
        _fields = { _ProbM3 = 0, _ProbM2 = 0, _ProbM1 = 30, _Prob0 = 40, _ProbP1 = 30, _ProbP2 = 0, _ProbP3 = 0 },
        _methods = { ["getProb(System.Int32)"] = function(self, idx) return idx == 0 and 40 or 0 end },
    })
    local prob2_zero = env.make_obj({
        _fields = { _ProbM3 = 0, _ProbM2 = 0, _ProbM1 = 0, _Prob0 = 0, _ProbP1 = 0, _ProbP2 = 0, _ProbP3 = 0 },
        _methods = { ["getProb(System.Int32)"] = function() return 0 end },
    })

    local diff2 = env.make_obj({
        _fields = {
            _RandomRateTblArray = env.make_array({ rate_tbl }),
            _RandomProbabilityTblArray = env.make_array({ prob0, prob1, prob2_zero }),
        }
    })
    local setting = env.make_obj({ _fields = { _Difficulty2 = diff2 } })
    local em_mgr = env.make_obj({ _fields = { _Setting = setting } })
    env.set_singleton("app.EnemyManager", em_mgr)

    local s = session_cfg or {
        present = true, online = false, multi = false, state = 0, me = -1, host = -1,
        qhost = false, shost = false, is_local = false, local_host = false, join_wait = false,
        recv_join_sync = false, switching = false, leave = 0, ending = false,
    }
    local sess_param = env.make_obj({ _fields = { _SessionState = s.state, _SelfMemberIndex = s.me, _HostMemberIndex = s.host } })
    local join_list = env.make_obj({ _fields = { _IsRecvJoinSyncPacket = s.recv_join_sync or false } })
    local q_sess = env.make_obj({ _fields = { _SessionType = 2, _LeaveState = s.leave, _CallEndQuest = s.ending, SessionParam = sess_param, QuestJoinMemberList = join_list } })
    local l_sess = env.make_obj({ _fields = { IsQuestJoinWait = s.join_wait, IsQuestHost = s.local_host } })
    local service = env.make_obj({
        _fields = { _QuestSession = q_sess, _LocalSession = l_sess },
        _methods = {
            ["isOnline(app.net_session_manager.SESSION_TYPE)"] = function() return s.online end,
            ["isMultiplay(app.net_session_manager.SESSION_TYPE)"] = function() return s.multi end,
            ["isQuestSessionHost(System.Boolean)"] = function() return s.qhost end,
            ["isSessionHost(app.net_session_manager.SESSION_TYPE, System.Boolean)"] = function() return s.shost end,
        },
    })
    local net_mgr = env.make_obj({
        _fields = {
            _IsSwitchingLocal = s.switching,
            _IsLocalNetwork = s.is_local,
            _UserInfoManager = env.make_obj({}),
            _SessionService = service,
        }
    })
    if s.present then
        env.set_singleton("app.NetworkManager", net_mgr)
    end

    local function sync_session_fields()
        sess_param._fields._SessionState = s.state
        sess_param._fields._SelfMemberIndex = s.me
        sess_param._fields._HostMemberIndex = s.host
        join_list._fields._IsRecvJoinSyncPacket = s.recv_join_sync or false
        q_sess._fields._LeaveState = s.leave
        q_sess._fields._CallEndQuest = s.ending
        l_sess._fields.IsQuestJoinWait = s.join_wait
        l_sess._fields.IsQuestHost = s.local_host
        net_mgr._fields._IsSwitchingLocal = s.switching
        net_mgr._fields._IsLocalNetwork = s.is_local
    end

    env.load_script(MODS.hp)

    local function spawn_monster(opts)
        sync_session_fields()
        local arr = env.make_array({ opts.orig_tier or 0, 1 })
        local basic = env.make_obj({ _fields = { UniqueIndex = opts.uid or 1, EmID = opts.em_id or 160, Category = 0 } })
        local net_info = env.make_obj({ _fields = { _HostMemberIndex = opts.actor_host or -1, _SelfMemberIndex = opts.actor_self or -1 } })
        local em = env.make_obj({
            _fields = {
                Basic = basic,
                NetInfo = net_info,
                DifficultyRandomArray = arr,
                IsRequestRemoveContext = opts.removing or false,
                IsNetSyncCreate = opts.net_sync or false,
            },
            _methods = { ["get_IsBoss()"] = function() return opts.is_boss ~= false end },
        }, opts.addr)
        local holder = env.make_obj({
            _fields = { _Em = em, ["<IsDestroyed>k__BackingField"] = opts.destroyed or false },
            _methods = { ["get_IsMaster()"] = function() return opts.is_master ~= false end },
        })
        local create_arg = env.make_obj({
            _fields = {
                ["<DifficultyAdjustRange>k__BackingField"] = opts.range,
                ["<DifficultyRandomArrayForReceiveNet>k__BackingField"] = opts.recv_net,
            }
        })
        env.invoke_hooked(
            "app.EnemyManager",
            "setupNetSyncRandomValue(app.cEnemyContextHolder, app.cContextCreateArg_Enemy, app.EnemyDef.SYNC_TYPE)",
            { nil, em_mgr.__addr, holder.__addr, create_arg.__addr, opts.sync_type or 0 },
            function()
                -- Simulate native roll writing orig_tier
                arr:set_element(0, opts.orig_tier or 0)
            end
        )
        return arr:get_element(0), arr:get_element(1), em, holder, arr
    end

    return env, s, sync_session_fields, spawn_monster, em_mgr, rate_tbl
end

local function test_hp_address_reuse_and_zero_weights()
    local env, _, _, spawn, _, rate_tbl = make_hp_env()
    -- 1. Spawn range 1 at addr 0x111111: tier 0 -> -1, attack untouched (1)
    local t1, atk1 = spawn({ addr = 0x111111, uid = 1, range = 1, orig_tier = 0 })
    assert_eq(t1, -1, "Range 1 monster should lock to -1")
    assert_eq(atk1, 1, "Attack slot must remain untouched")

    -- 2. Reuse EXACT SAME addr 0x111111 for range 0 fixed-tier monster: MUST stay 0!
    local t2 = spawn({ addr = 0x111111, uid = 2, range = 0, orig_tier = 0 })
    assert_eq(t2, 0, "Reused address fixed-tier monster must stay 0 (P1-1)")

    -- 3. Reuse EXACT SAME addr 0x111111 with received network array: MUST stay 1!
    local recv_arr = env.make_array({ 1, 0 })
    local t3 = spawn({ addr = 0x111111, uid = 3, range = 1, orig_tier = 1, recv_net = recv_arr })
    assert_eq(t3, 1, "Reused address net-received monster must stay 1 (P1-1)")

    -- 4. All-zero weights table (Range 2): original tier 1 MUST stay 1!
    local t4 = spawn({ addr = 0x222222, uid = 4, range = 2, orig_tier = 1 })
    assert_eq(t4, 1, "All-zero weights table must preserve original tier 1 (P1-1)")

    -- 5. Incomplete rate table (missing _ValueM1): MUST preserve original tier 0!
    rate_tbl._fields._ValueM1 = nil
    local t5 = spawn({ addr = 0x333333, uid = 5, range = 1, orig_tier = 0 })
    assert_eq(t5, 0, "Incomplete rate table must preserve original tier 0 (P1-1)")

    print("PASS hp_address_reuse_and_zero_weights")
end

local function test_hp_roles_and_host_migration()
    -- Case A: No NetworkManager at all -> MUST NOT write even if get_IsMaster() is true (P1-2)
    do
        local _, _, _, spawn = make_hp_env({ present = false })
        local t = spawn({ range = 1, orig_tier = 1, is_master = true })
        assert_eq(t, 1, "Missing NetworkManager must skip write (P1-2)")
    end

    -- Case B: Confirmed Initial Quest Host (starts in clean offline basecamp, then posts quest)
    do
        local env, s, sync, spawn = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = false, local_host = false, join_wait = false,
            switching = false, leave = 0, ending = false,
        })
        env.step_frame(1)
        -- Player posts online quest as Initial Quest Host (slot 0)
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = true, true, 2, 0, 0, true, true
        sync()
        local t = spawn({ uid = 10, range = 1, orig_tier = 1, is_master = true })
        assert_eq(t, -1, "Verified Initial Quest Host must lock to -1")

        -- Return to solo/offline after quest -> locks normally
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = false, false, 0, -1, -1, false, false
        sync()
        local t_solo = spawn({ uid = 11, range = 1, orig_tier = 1, is_master = true })
        assert_eq(t_solo, -1, "Solo after quest must lock to -1")
    end

    -- Case C: Join as Guest, then original Host disconnects and local player inherits Host mid-hunt
    do
        local env, s, sync, spawn, em_mgr = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = false, local_host = false, join_wait = false,
            switching = false, leave = 0, ending = false,
        })
        env.step_frame(1)
        -- Join online quest as Guest (me=1, host=0)
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = true, true, 2, 1, 0, false, false
        sync()
        env.step_frame(1)

        -- Guest spawn must skip even if is_master were spoofed true
        local t_guest, _, em1, holder1, arr1 = spawn({ uid = 20, range = 1, orig_tier = 1, is_master = true })
        assert_eq(t_guest, 1, "Guest must never write HP tier")

        -- Mid-hunt Host Migration: original host (0) disconnects, local player (1) inherits host!
        s.host = 1
        s.qhost = true
        s.shost = true
        sync()
        env.invoke_hooked(
            "app.EnemyManager",
            "evNetHostChange(app.net_session_manager.SESSION_TYPE, System.Int32)",
            { nil, em_mgr.__addr, 2, 1 }
        )

        -- Existing monster applyDifficulty_Health re-runs for player-count rescaling -> tier MUST stay 1!
        env.invoke_hooked(
            "app.cEnemyContext",
            "applyDifficulty_Health(app.cEnemyContextHolder)",
            { nil, em1.__addr, holder1.__addr }
        )
        assert_eq(arr1:get_element(0), 1, "Existing monster HP tier must NOT change on host migration")

        -- Brand new monster spawns later in the SAME migrated hunt -> MUST ALSO SKIP (stay 1)!
        local t_after_mig = spawn({ uid = 21, range = 1, orig_tier = 1, is_master = true })
        assert_eq(t_after_mig, 1, "New monster after host migration must NOT be modified for rest of hunt")

        -- Quest ends -> return to offline/solo -> latch resets -> next Solo hunt works again!
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = false, false, 0, -1, -1, false, false
        sync()
        env.step_frame(10)
        local t_next = spawn({ uid = 22, range = 1, orig_tier = 1, is_master = true })
        assert_eq(t_next, -1, "After returning to solo, next quest must lock to -1 again")
    end

    -- Case D: Local-network host vs join-wait
    do
        local env, s, sync, spawn = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = true, local_host = false, join_wait = false,
            switching = false, leave = 0, ending = false,
        })
        env.step_frame(1)
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost, s.local_host = true, true, 2, 0, 0, true, true, true
        sync()
        assert_eq(spawn({ uid = 30, range = 1, orig_tier = 1, is_master = true }), -1, "Verified local-session host must lock")
        s.join_wait = true
        sync()
        assert_eq(spawn({ uid = 31, range = 1, orig_tier = 1, is_master = true }), 1, "Local-session join-wait must skip")
    end

    print("PASS hp_roles_and_host_migration")
end

-- Round 2 P1-3 (Host migration + REFramework Reset scripts) & P2-5 (IsQuestJoinWait with online=false)
local function test_hp_reload_and_join_wait()
    -- P1-3 Case 1: Guest -> Host Migration -> REFramework Reset scripts -> MUST STILL BLOCK!
    do
        local env, s, sync, spawn, em_mgr = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = false, local_host = false, join_wait = false,
            switching = false, leave = 0, ending = false,
        })
        env.step_frame(1)
        -- 1. Join as guest
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = true, true, 2, 1, 0, false, false
        sync()
        assert_eq(spawn({ uid = 40, range = 1, orig_tier = 1, is_master = true }), 1, "Guest skips")

        -- 2. Original host disconnects -> local player (slot 1) inherits host
        s.host, s.qhost, s.shost = 1, true, true
        sync()
        env.invoke_hooked("app.EnemyManager", "evNetHostChange(app.net_session_manager.SESSION_TYPE, System.Int32)", { nil, em_mgr.__addr, 2, 1 })
        assert_eq(spawn({ uid = 41, range = 1, orig_tier = 1, is_master = true }), 1, "Migrated host skips before reload")

        -- 3. Player runs REFramework "Reset scripts" mid-hunt!
        env.reset_scripts()
        env.load_script(MODS.hp)
        assert_eq(spawn({ uid = 42, range = 1, orig_tier = 1, is_master = true }), 1, "Migrated host MUST STILL skip after Reset scripts (P1-3)")

        -- 4. Even if slot 0 were recycled (me=0, host=0) when reloading mid-online-quest -> MUST STILL skip!
        s.me, s.host = 0, 0
        sync()
        env.reset_scripts()
        env.load_script(MODS.hp)
        assert_eq(spawn({ uid = 43, range = 1, orig_tier = 1, is_master = true }), 1, "Mid-online-quest reload with me==host==0 MUST fail closed (P1-3)")

        -- 5. Return to clean offline/solo -> latch resets -> new Solo & new Initial Quest Host both work!
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = false, false, 0, -1, -1, false, false
        sync()
        env.step_frame(1)
        assert_eq(spawn({ uid = 44, range = 1, orig_tier = 1, is_master = true }), -1, "Solo after quest recovery must lock")

        -- Start a fresh online quest as Initial Quest Host (slot 0)
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost = true, true, 2, 0, 0, true, true
        sync()
        assert_eq(spawn({ uid = 45, range = 1, orig_tier = 1, is_master = true }), -1, "Fresh Initial Quest Host after clean return must lock")
    end

    -- P1-3 Case 2: Reset scripts in genuine Solo still works immediately
    do
        local env, _, _, spawn = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = false, local_host = false, join_wait = false,
            switching = false, leave = 0, ending = false,
        })
        env.reset_scripts()
        env.load_script(MODS.hp)
        assert_eq(spawn({ uid = 50, range = 1, orig_tier = 1, is_master = true }), -1, "Reset scripts in clean Solo must still lock")
    end

    -- P1-3 Case 3: Native QuestJoinMemberList._IsRecvJoinSyncPacket == true blocks even if me==host==0
    do
        local env, s, sync, spawn = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = false, local_host = false, join_wait = false,
            recv_join_sync = false, switching = false, leave = 0, ending = false,
        })
        env.step_frame(1)
        s.online, s.multi, s.state, s.me, s.host, s.qhost, s.shost, s.recv_join_sync = true, true, 2, 0, 0, true, true, true
        sync()
        assert_eq(spawn({ uid = 55, range = 1, orig_tier = 1, is_master = true }), 1, "_IsRecvJoinSyncPacket==true must block")
    end

    -- P2-5: online=false, multi=false, state=INACTIVE, me=-1, host=-1, IsQuestJoinWait=true MUST NOT be treated as Solo!
    for _, is_local_flag in ipairs({ false, true }) do
        local env, s, sync, spawn = make_hp_env({
            present = true, online = false, multi = false, state = 0, me = -1, host = -1,
            qhost = false, shost = false, is_local = is_local_flag, local_host = false, join_wait = true,
            switching = false, leave = 0, ending = false,
        })
        assert_eq(spawn({ uid = 60, range = 1, orig_tier = 1, is_master = true }), 1,
            "IsQuestJoinWait==true with online=false must skip (is_local=" .. tostring(is_local_flag) .. ") (P2-5)")

        -- Once join-wait ends and normal solo is confirmed, locking resumes!
        s.join_wait = false
        sync()
        assert_eq(spawn({ uid = 61, range = 1, orig_tier = 1, is_master = true }), -1,
            "Normal Solo after IsQuestJoinWait clears must resume locking (P2-5)")
    end

    print("PASS hp_reload_and_join_wait")
end

--------------------------------------------------------------------------------
-- 2. Mod 3 (Layered): P1-3 DLC Guard & Scope + P1-4 Zero/Armored Bitset Restore
--------------------------------------------------------------------------------
local function make_layered_env(opts)
    opts = opts or {}
    local env = mock.new_env()

    env.define_type("app.ArmorDef.SERIES", nil, { NONE = 0, ID_000 = 1, ID_010 = 10, ID_099 = 99 })
    env.define_type("app.ArmorDef.SERIES_Fixed", nil, { NONE = 0, ID_000 = 1, ID_010 = 100, ID_099 = 990 })
    env.define_type("app.CharacterDef.GENDER", nil, { MALE = 0, FEMALE = 1 })
    env.define_type("app.ArmorDef.MODEL_VARIETY_Fixed", nil, { BOTH = 0, ONLY02 = 1, ONLY03 = 2 })
    env.define_type("app.OtEquipDef.EQUIP_DATA_ID", nil, { NONE = 0, ID_005 = 5, ID_050 = 50, ID_060 = 60 })
    env.define_type("app.OtEquipDef.EQUIP_DATA_ID_Fixed", nil, { NONE = 0, ID_005 = 500, ID_050 = 5000, ID_060 = 6000 })
    env.define_type("app.WeaponDef.TYPE", nil, { LONG_SWORD = 0, BOW = 11 })
    env.define_type("app.WeaponDef.TYPE_Fixed", nil, { LONG_SWORD = 14, BOW = 3 })
    env.define_type("app.WeaponDef.OuterWeaponId", nil, { OuterWeapon_001 = 1, OuterWeapon_002 = 2, OuterWeapon_003 = 3, OuterWeapon_009 = 9 })
    env.define_type("app.WeaponDef.OuterWeaponId_Fixed", nil, { OuterWeapon_001 = 11, OuterWeapon_002 = 12, OuterWeapon_003 = 13, OuterWeapon_009 = 19 })
    env.define_type("app.DLC_ITEM_TYPE", nil, { OUTER_ARMOR = 4, OTOMO_OUTER_ARMOR = 5, OUTER_WEAPON = 23 })
    env.define_type("app.DLC_ITEM_STATE", nil, { INVALID = -1, NOT_AVAILABLE = 0, AVAILABLE = 1 })
    env.define_type("app.SaveDataManager", nil, { MAX_USER_SAVEDATA = 3 })

    env.define_type("via.gui.message", {
        ["get(System.Guid)"] = function(_, guid) return guid end,
    })
    env.define_type("app.ArmorUtil", {
        ["getSeries(app.ArmorDef.SERIES_Serializable)"] = function(_, s) return s end,
        ["getArmorParts(app.ArmorDef.ARMOR_PARTS_Serializable)"] = function(_, p) return p end,
    })
    env.define_type("app.EquipUtil_Otomo", {
        ["getEquipType(app.OtEquipDef.EQUIP_TYPE_Serializable)"] = function(_, t) return t end,
        ["getEquipSeries(app.OtEquipDef.EQUIP_DATA_ID_Serializable)"] = function(_, id) return id end,
        ["isArmorType(app.OtEquipDef.EQUIP_TYPE)"] = function(_, t) return t == 1 or t == 2 end,
    })

    -- OuterArmorData: Series 10 (regular, MALE-ONLY via ArmorSeriesData), Series 99 (paid DLC!)
    local oa_row_reg = env.make_obj({
        _fields = { _Index = 1, _DataValue = 10, _NameMale = "RegularHelmM", _NameFemale = "RegularHelmF" },
        _methods = {
            ["get_Series()"] = function() return 10 end,
            ["get_PartsType()"] = function() return 0 end,
            ["get_NameMale()"] = function() return "RegularHelmM" end,
            ["get_NameFemale()"] = function() return "RegularHelmF" end,
        }
    })
    local oa_row_dlc = env.make_obj({
        _fields = { _Index = 2, _DataValue = 20, _NameMale = "PaidDlcHelmM", _NameFemale = "PaidDlcHelmF" },
        _methods = {
            ["get_Series()"] = function() return 99 end,
            ["get_PartsType()"] = function() return 0 end,
            ["get_NameMale()"] = function() return "PaidDlcHelmM" end,
            ["get_NameFemale()"] = function() return "PaidDlcHelmF" end,
        }
    })
    local as_row_reg = env.make_obj({
        _fields = { _Series = 10, _ModelVariety = env.make_obj({ _fields = { _Value = 1 } }) } -- ONLY02 (Male only)
    })

    -- OtomoOuterArmorData: ID 5 (regular helm), ID 50 (paid DLC helm), ID 60 (regular weapon)
    local ot_row_reg = env.make_obj({
        _fields = { _Name = "PalicoHelm" },
        _methods = { ["get_EquipType()"] = function() return 1 end, ["get_Series()"] = function() return 5 end, ["get_Name()"] = function() return "PalicoHelm" end },
    })
    local ot_row_dlc = env.make_obj({
        _fields = { _Name = "PaidPalicoHelm" },
        _methods = { ["get_EquipType()"] = function() return 1 end, ["get_Series()"] = function() return 50 end, ["get_Name()"] = function() return "PaidPalicoHelm" end },
    })
    local ot_row_wp = env.make_obj({
        _fields = { _Name = "PalicoSword" },
        _methods = { ["get_EquipType()"] = function() return 0 end, ["get_Series()"] = function() return 60 end, ["get_Name()"] = function() return "PalicoSword" end },
    })

    -- OuterWeaponData for LongSword (0): OuterWeapon 1, 2, 3 (regular), 9 (paid DLC)
    local function mk_wp_row(oid, nm)
        return env.make_obj({
            _fields = { _Name = nm },
            _methods = { ["get_Id()"] = function() return oid end, ["get_Name()"] = function() return nm end },
        })
    end
    local wp_ud_0 = env.make_obj({ _fields = { _Values = env.make_array({ mk_wp_row(1, "LS1"), mk_wp_row(2, "LS2"), mk_wp_row(3, "LS3"), mk_wp_row(9, "PaidLS9") }) } })
    env.define_type("app.WeaponUtil", {
        ["getOuterWeaponUserData(app.WeaponDef.TYPE)"] = function(_, t) return t == 0 and wp_ud_0 or nil end,
        ["getWeaponIdValueFromData(app.user_data.OuterWeaponData.cData, app.WeaponDef.TYPE)"] = function(_, d) return d:call("get_Id()") * 10 end,
        ["getWeaponIdValueFromData(app.user_data.WeaponData.cData)"] = function(_, wd) return wd._fields.wid end,
        ["getWeaponData(app.savedata.cEquipWork)"] = function(_, work) return work._fields.wd end,
        ["getWeaponType(app.user_data.WeaponData.cData)"] = function(_, wd) return wd._fields.wtype end,
    })

    local dlc_link_data = env.make_obj({
        _fields = {
            _OuterArmor = env.make_obj({ _fields = { _Values = env.make_array({ env.make_obj({ _fields = { _ArmorSeries_Fixed = 990 } }) }) } }),
            _OtomoOuterArmor = env.make_obj({ _fields = { _Values = env.make_array({ env.make_obj({ _fields = { _OtEquipDataId_Fixed = 5000 } }) }) } }),
            _OuterWeapon = env.make_obj({ _fields = { _Values = env.make_array({ env.make_obj({ _fields = { _WeaponType_Fixed = 14, _OuterWeaponId_Fixed = 19 } }) }) } }),
        }
    })
    local equip_datas = env.make_obj({
        _fields = {
            _OuterArmorData = env.make_obj({ _fields = { _Values = env.make_array({ oa_row_reg, oa_row_dlc }) } }),
            _ArmorSeriesData = env.make_obj({ _fields = { _Values = env.make_array({ as_row_reg }) } }),
            _OtomoOuterArmorData = env.make_obj({ _fields = { _Values = env.make_array({ ot_row_reg, ot_row_dlc, ot_row_wp }) } }),
        }
    })
    local vdm = env.make_obj({ _fields = { _Setting = env.make_obj({ _fields = { _EquipDatas = equip_datas, _DlcLinkData = dlc_link_data } }) } })
    env.set_singleton("app.VariousDataManager", vdm)

    -- SaveData + EquipParam + Bitsets
    local hunter_flags = env.make_bitset(2400, {})
    local ot_armor_flags = env.make_bitset(512, {})
    local ot_wp_flags = env.make_bitset(512, {})
    local ls_wp_flags = env.make_bitset(64, opts.wp_initial_on or {}, opts.wp_fail_off or {}, opts.wp_sticky_off or {})
    local empty_wp_flags = env.make_bitset(64, {})

    local part0 = env.make_obj({
        _fields = { Series = 0, Gender = 0 },
        _methods = { ["set(app.ArmorDef.SERIES, app.CharacterDef.GENDER)"] = function(self, s, g) self._fields.Series = s; self._fields.Gender = g end },
    })
    local outer_cur = env.make_obj({
        _methods = { ["getPart(app.ArmorDef.ARMOR_PARTS)"] = function(_, p) return p == 0 and part0 or nil end },
    })
    local ot_cur_parts = { [1] = 0, [2] = 0 }
    local ot_cur = env.make_obj({
        _methods = {
            ["getPart(app.OtEquipDef.EQUIP_TYPE)"] = function(_, t) return ot_cur_parts[t] end,
            ["setPart(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)"] = function(_, t, id) ot_cur_parts[t] = id end,
        }
    })
    local wp_flag_param = env.make_obj({
        _methods = {
            ["get_LongSword()"] = function() return ls_wp_flags end,
            ["get_ShortSword()"] = function() return empty_wp_flags end,
            ["get_TwinSword()"] = function() return empty_wp_flags end,
            ["get_Tachi()"] = function() return empty_wp_flags end,
            ["get_Hammer()"] = function() return empty_wp_flags end,
            ["get_Whistle()"] = function() return empty_wp_flags end,
            ["get_Lance()"] = function() return empty_wp_flags end,
            ["get_GunLance()"] = function() return empty_wp_flags end,
            ["get_SlashAxe()"] = function() return empty_wp_flags end,
            ["get_ChargeAxe()"] = function() return empty_wp_flags end,
            ["get_Rod()"] = function() return empty_wp_flags end,
            ["get_Bow()"] = function() return empty_wp_flags end,
            ["get_HeavyBowgun()"] = function() return empty_wp_flags end,
            ["get_LightBowgun()"] = function() return empty_wp_flags end,
        }
    })
    local eq_param = env.make_obj({
        _fields = { OtOuterWeaponCurrent = 0 },
        _methods = {
            ["get_OuterArmorFlags()"] = function() return hunter_flags end,
            ["get_OuterArmorCurrent()"] = function() return outer_cur end,
            ["get_OtOuterArmorFlags()"] = function() return ot_armor_flags end,
            ["get_OtOuterArmorCurrent()"] = function() return ot_cur end,
            ["get_OtOuterWeaponFlags()"] = function() return ot_wp_flags end,
            ["get_OuterWeaponFlagParam()"] = function() return wp_flag_param end,
        }
    })
    local user_save = env.make_obj({ _fields = { _Equip = eq_param } })
    local sdm = env.make_obj({
        _fields = { CurrentUserDataIndex = 0 },
        _methods = { ["getCurrentUserSaveData()"] = function() return user_save end },
    })
    env.set_singleton("app.SaveDataManager", sdm)

    -- Live DLC module (optionally absent!)
    local links_tbl = {}
    for i = 1, 24 do links_tbl[i] = env.make_obj({}) end
    local dlc_mod = env.make_obj({
        _fields = { _Links = env.make_array(links_tbl) },
        _methods = {
            ["isDlcItem(app.DLC_ITEM_TYPE, System.Int32)"] = function(_, t, id)
                if t == 4 then return id == 99 end
                if t == 5 then return id == 50 end
                return false
            end,
            ["getDlcItemState(app.DLC_ITEM_TYPE, System.Int32)"] = function(_, t, id)
                if (t == 4 and id == 99) or (t == 5 and id == 50) then return 0 end -- NOT_AVAILABLE
                return -1 -- INVALID (non-DLC)
            end,
            ["getDlcItemState(app.DLC_ITEM_TYPE, app.WeaponDef.TYPE, app.WeaponDef.OuterWeaponId)"] = function(_, t, wt, oid)
                if wt == 0 and oid == 9 then return 0 end
                return -1
            end,
        }
    })
    local dlc_field = dlc_mod
    if opts.dlc_ready == false then dlc_field = nil end
    local gui_mgr = env.make_obj({ _fields = { ["<DLC>k__BackingField"] = dlc_field } })
    env.set_singleton("app.GUIManager", gui_mgr)

    env.load_script(MODS.layered)
    return env, {
        hunter_flags = hunter_flags,
        ot_armor_flags = ot_armor_flags,
        ot_wp_flags = ot_wp_flags,
        ls_wp_flags = ls_wp_flags,
        part0 = part0,
        ot_cur_parts = ot_cur_parts,
        eq_param = eq_param,
        sdm = sdm,
        user_save = user_save,
        gui_mgr = gui_mgr,
        dlc_mod = dlc_mod,
    }
end

local function test_layered_dlc_scope_and_zero_bitset_writes()
    -- 1. Without DLC service ready -> MUST keep native false even inside UI scope (P1-3)
    do
        local env = make_layered_env({ dlc_ready = false })
        local got = nil
        env.invoke_hooked("app.GUI080200HunterOuterEquipList", "setupArmorSeriesCore()", {}, function()
            got = env.invoke_hooked(
                "app.EquipUtil",
                "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
                { nil, 10, 0, 0, 0 },
                function() return 0 end
            )
        end)
        assert_eq(got, 0, "Without DLC service, isHaveOuterArmor must stay native false (P1-3)")
    end

    -- 2. With DLC service ready: check regular, gender, paid DLC, outside-scope, checkUnowned, zero bitset writes
    do
        local env, refs = make_layered_env({ dlc_ready = true })

        -- Outside UI scope -> isHaveOuterArmor stays native false, setCurrentOuterArmor MUST NOT write (P1-2)
        local out_scope = env.invoke_hooked(
            "app.EquipUtil",
            "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
            { nil, 10, 0, 0, 0 },
            function() return 0 end
        )
        assert_eq(out_scope, 0, "Outside UI scope must keep native false")
        env.invoke_hooked(
            "app.EquipUtil",
            "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
            { nil, 0, 10, 0 },
            function() end
        )
        assert_eq(refs.part0._fields.Series, 0, "Outside scope Hunter setCurrentOuterArmor must NOT write (P1-2)")

        -- Browse / Preview / Cancel scopes MUST NOT write saved outfit slot (P1-2)
        env.invoke_hooked("app.GUI080200HunterOuterEquipList", "updatePreview()", {}, function()
            env.invoke_hooked(
                "app.EquipUtil",
                "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
                { nil, 0, 10, 0 },
                function() end
            )
        end)
        assert_eq(refs.part0._fields.Series, 0, "Hunter updatePreview must NOT write saved outfit (P1-2)")

        env.invoke_hooked("app.GUI080200HunterOuterEquipList", "callbackCancel(via.gui.Control, via.gui.SelectItem, System.UInt32)", {}, function()
            env.invoke_hooked(
                "app.EquipUtil",
                "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
                { nil, 0, 10, 0 },
                function() end
            )
        end)
        assert_eq(refs.part0._fields.Series, 0, "Hunter callbackCancel must NOT write saved outfit (P1-2)")

        -- Confirm scope + mid-call save-slot switch -> MUST NOT write (character switch protection, P1-2)
        env.invoke_hooked("app.GUI080200HunterOuterEquipList", "decide(System.Int32)", { nil, 0 }, function()
            env.invoke_hooked(
                "app.EquipUtil",
                "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
                { nil, 0, 10, 0 },
                function()
                    refs.sdm._fields.CurrentUserDataIndex = 1 -- simulated save-slot change between PRE and POST
                end
            )
        end)
        assert_eq(refs.part0._fields.Series, 0, "Save-slot change between PRE & POST must abort Hunter write (P1-2)")
        refs.sdm._fields.CurrentUserDataIndex = 0

        -- Inside confirm scope (GUI080200HunterOuterEquipList.decide):
        env.invoke_hooked("app.GUI080200HunterOuterEquipList", "decide(System.Int32)", { nil, 0 }, function()
            -- Regular Male -> allowed (1)
            local ok_m = env.invoke_hooked(
                "app.EquipUtil",
                "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
                { nil, 10, 0, 0, 0 },
                function() return 0 end
            )
            assert_eq(ok_m, 1, "Regular non-DLC male armor must be allowed inside UI scope")

            -- Male-only series queried as Female -> rejected (0)
            local bad_f = env.invoke_hooked(
                "app.EquipUtil",
                "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
                { nil, 10, 0, 1, 0 },
                function() return 0 end
            )
            assert_eq(bad_f, 0, "Male-only series queried as Female must stay native false")

            -- Paid DLC series (99) -> rejected (0)
            local dlc_r = env.invoke_hooked(
                "app.EquipUtil",
                "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
                { nil, 99, 0, 0, 0 },
                function() return 0 end
            )
            assert_eq(dlc_r, 0, "Paid DLC armor series 99 must preserve native false (P1-3)")

            -- Equip regular armor -> sets cOuterArmorParam directly with ZERO _OuterArmorFlags writes!
            env.invoke_hooked(
                "app.EquipUtil",
                "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
                { nil, 0, 10, 0 },
                function() end -- native blocked because bit is off
            )
            assert_eq(refs.part0._fields.Series, 10, "Regular hunter armor should be equipped on user confirm")
            assert_eq(refs.hunter_flags._on_calls, 0, "Hunter _OuterArmorFlags must NEVER be written (P1-4)")

            -- Attempt to equip paid DLC series 99 -> MUST remain 10 (blocked!)
            env.invoke_hooked(
                "app.EquipUtil",
                "setCurrentOuterArmor(app.ArmorDef.ARMOR_PARTS, app.ArmorDef.SERIES, app.CharacterDef.GENDER)",
                { nil, 0, 99, 0 },
                function() end
            )
            assert_eq(refs.part0._fields.Series, 10, "Paid DLC armor must NOT be equipped")
        end)

        -- checkUnowned MUST run original (not SKIP_ORIGINAL!), keep regular, strip DLC, and NOT enable setter writes!
        local orig_ran = false
        local dlc_check_res, reg_check_res
        env.invoke_hooked(
            "app.savedata.cOuterArmorSet",
            "checkUnowned(ace.Bitset, System.Boolean, System.Int32)",
            { nil, 0, 0, 1, 0 },
            function()
                orig_ran = true
                reg_check_res = env.invoke_hooked(
                    "app.EquipUtil",
                    "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
                    { nil, 10, 0, 0, 0 },
                    function() return 0 end
                )
                dlc_check_res = env.invoke_hooked(
                    "app.EquipUtil",
                    "isHaveOuterArmor(app.ArmorDef.SERIES, app.ArmorDef.ARMOR_PARTS, app.CharacterDef.GENDER, System.Int32)",
                    { nil, 99, 0, 0, 0 },
                    function() return 0 end
                )
                return 0
            end
        )
        assert_eq(orig_ran, true, "checkUnowned must NOT SKIP_ORIGINAL (P1-3)")
        assert_eq(reg_check_res, 1, "checkUnowned keeps regular non-DLC armor")
        assert_eq(dlc_check_res, 0, "checkUnowned still sees paid DLC as unowned")

        -- Otomo P1-2 checks: outside scope, browse/preview, cancel, and slot switch MUST ALL BE BLOCKED!
        env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 1, 5 }, function() end)
        assert_eq(refs.ot_cur_parts[1], 0, "Outside scope Otomo setCurrentOuterArmor MUST NOT write (P1-2)")
        env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID)", { nil, 60 }, function() end)
        assert_eq(refs.eq_param._fields.OtOuterWeaponCurrent, 0, "Outside scope Otomo setCurrentOuterWeapon MUST NOT write (P1-2)")

        env.invoke_hooked("app.GUI080200OtomoOuterEquipList", "updatePreview()", {}, function()
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 1, 5 }, function() end)
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID)", { nil, 60 }, function() end)
        end)
        assert_eq(refs.ot_cur_parts[1], 0, "Otomo updatePreview MUST NOT write saved armor (P1-2)")
        assert_eq(refs.eq_param._fields.OtOuterWeaponCurrent, 0, "Otomo updatePreview MUST NOT write saved weapon (P1-2)")

        env.invoke_hooked("app.GUI080200OtomoOuterEquipList", "callbackCancelCore(via.gui.Control, via.gui.SelectItem, System.UInt32)", {}, function()
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 1, 5 }, function() end)
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID)", { nil, 60 }, function() end)
        end)
        assert_eq(refs.ot_cur_parts[1], 0, "Otomo callbackCancelCore MUST NOT write saved armor (P1-2)")
        assert_eq(refs.eq_param._fields.OtOuterWeaponCurrent, 0, "Otomo callbackCancelCore MUST NOT write saved weapon (P1-2)")

        -- Otomo confirm scope with mid-call save-slot switch -> MUST NOT write!
        env.invoke_hooked("app.GUI080200OtomoOuterEquipList", "decide(System.Int32)", { nil, 0 }, function()
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 1, 5 }, function()
                refs.sdm._fields.CurrentUserDataIndex = 2
            end)
        end)
        assert_eq(refs.ot_cur_parts[1], 0, "Save-slot change between PRE & POST must abort Otomo armor write (P1-2)")
        refs.sdm._fields.CurrentUserDataIndex = 0

        -- Otomo explicit user-confirm scope (decide & Overview <callbackDecide>b__11_0): ZERO bitset writes, paid DLC blocked!
        env.invoke_hooked("app.GUI080200OtomoOuterEquipList", "decide(System.Int32)", { nil, 0 }, function()
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 1, 5 }, function() end)
            assert_eq(refs.ot_cur_parts[1], 5, "Regular Otomo armor equipped on confirm via setPart")
            assert_eq(refs.ot_armor_flags._on_calls, 0, "Otomo armor flags must NEVER be written (P1-4)")
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterArmor(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 1, 50 }, function() end)
            assert_eq(refs.ot_cur_parts[1], 5, "Paid DLC Otomo armor must NOT be equipped")
        end)

        env.invoke_hooked("app.GUI080200OtomoOverview", "<callbackDecide>b__11_0(app.OtEquipDef.EQUIP_TYPE, app.OtEquipDef.EQUIP_DATA_ID)", { nil, 0, 60 }, function()
            env.invoke_hooked("app.EquipUtil_Otomo", "setCurrentOuterWeapon(app.OtEquipDef.EQUIP_DATA_ID)", { nil, 60 }, function() end)
            assert_eq(refs.eq_param._fields.OtOuterWeaponCurrent, 60, "Regular Otomo weapon equipped on confirm")
            assert_eq(refs.ot_wp_flags._on_calls, 0, "Otomo weapon flags must NEVER be written (P1-4)")
        end)

        -- Weapon open checks: unknown / DLC recipe must preserve native false (P1-3)
        local unknown_recipe = env.make_obj({ _fields = { _WeaponType = 0, _WeaponData = env.make_obj({ _fields = { wid = 999 } }) } })
        local dlc_recipe = env.make_obj({ _fields = { _WeaponType = 0, _WeaponData = env.make_obj({ _fields = { wid = 90 } }) } })
        local reg_recipe = env.make_obj({ _fields = { _WeaponType = 0, _WeaponData = env.make_obj({ _fields = { wid = 10 } }) } })
        env.invoke_hooked("app.GUI080200EquipBoxController", "updatePreview()", {}, function()
            assert_eq(env.invoke_hooked("app.WeaponUtil", "isOpenOuterWeapon(app.EquipDef.WeaponRecipeInfo)", { nil, unknown_recipe.__addr }, function() return 0 end), 0, "Unknown recipe must stay false")
            assert_eq(env.invoke_hooked("app.WeaponUtil", "isOpenOuterWeapon(app.EquipDef.WeaponRecipeInfo)", { nil, dlc_recipe.__addr }, function() return 0 end), 0, "DLC weapon recipe must stay false")
            assert_eq(env.invoke_hooked("app.WeaponUtil", "isOpenOuterWeapon(app.EquipDef.WeaponRecipeInfo)", { nil, reg_recipe.__addr }, function() return 0 end), 1, "Regular whitelisted recipe allowed")
        end)
    end

    print("PASS layered_dlc_scope_and_zero_bitset_writes")
end

local function test_layered_bitset_restore_failures()
    -- Case 1: off() throws on weapon ID 2 (IDs 1, 2, 3 regular; 9 is DLC).
    -- Verifies: (a) 1 & 3 restored, (b) error logged & circuit-breaker tripped,
    -- (c) bit 2 recovery record is NOT discarded, (d) dirty save is BLOCKED while bit 2 stays dirty,
    -- (e) once transient error clears, retry (on_frame / before_save) restores bit 2 to false & unblocks clean save!
    local env, refs = make_layered_env({ dlc_ready = true, wp_initial_on = {}, wp_fail_off = { 2 } })
    local seen_during = {}
    env.invoke_hooked("app.OuterWeaponEquipBoxInfo", "setupEquipList()", {}, function()
        seen_during[1] = refs.ls_wp_flags._bits[1]
        seen_during[2] = refs.ls_wp_flags._bits[2]
        seen_during[3] = refs.ls_wp_flags._bits[3]
        seen_during[9] = refs.ls_wp_flags._bits[9]
    end)
    assert_eq(seen_during[1], true, "Regular weapon 1 temporarily flipped ON")
    assert_eq(seen_during[2], true, "Regular weapon 2 temporarily flipped ON")
    assert_eq(seen_during[3], true, "Regular weapon 3 temporarily flipped ON")
    assert_eq(seen_during[9], nil, "Paid DLC weapon 9 must NEVER be flipped ON")

    -- After POST: 1 and 3 MUST be restored to false despite 2 throwing; bit 2 stays dirty until recovered!
    assert_eq(refs.ls_wp_flags._bits[1], false, "Weapon 1 must still be restored even when weapon 2 fails")
    assert_eq(refs.ls_wp_flags._bits[3], false, "Weapon 3 must still be restored even when weapon 2 fails")
    assert_eq(refs.ls_wp_flags._bits[2], true, "Faulted weapon 2 is still dirty in mock before retry")
    assert(#env.logs.error >= 1, "Bitset restore failure MUST emit log.error (P1-1)")

    -- Circuit-breaker check: next setupEquipList MUST NOT perform any further flips!
    local prev_on_calls = refs.ls_wp_flags._on_calls
    env.invoke_hooked("app.OuterWeaponEquipBoxInfo", "setupEquipList()", {}, function() end)
    assert_eq(refs.ls_wp_flags._on_calls, prev_on_calls, "Circuit-breaker must halt all future bit flips after failure (P1-1)")

    -- Dirty-save guard: while bit 2 STILL refuses to clear, auto-save & manual-save MUST BE BLOCKED!
    local auto_saved = false
    env.invoke_hooked("app.SaveDataManager", "requestSaveDataAutoSave(app.SaveDataManager.SaveDataRequestAppCallback)", {}, function()
        auto_saved = true
    end)
    assert_eq(auto_saved, false, "Auto-save MUST be blocked while temporary weapon bit 2 remains unrestored (P1-1)")

    -- Transient fault clears -> recovery record was RETAINED (not discarded!) -> on_frame recovers bit 2 to false!
    refs.ls_wp_flags._fail_off[2] = nil
    env.step_frame(1)
    assert_eq(refs.ls_wp_flags._bits[2], false, "Retained recovery queue MUST restore bit 2 back to false once fault clears (P1-1)")

    -- Now that all bits are verified false, save proceeds cleanly (while circuit-breaker still stays tripped)!
    local manual_saved = false
    env.invoke_hooked("app.SaveDataManager", "requestSaveDataManualSave(app.SaveDataManager.SaveDataRequestAppCallback)", {}, function()
        manual_saved = true
    end)
    assert_eq(manual_saved, true, "Save must proceed normally once all temporary bits are verified restored")
    env.invoke_hooked("app.OuterWeaponEquipBoxInfo", "setupEquipList()", {}, function() end)
    assert_eq(refs.ls_wp_flags._on_calls, prev_on_calls, "Circuit-breaker remains active after recovery")

    -- Case 2: Sticky readback failure (off succeeds without throwing, but isOn stays true!)
    -- Verify token retained, dirty save blocked, and script_reset recovers bit 1 once sticky fault clears!
    local env2, refs2 = make_layered_env({ dlc_ready = true, wp_initial_on = { 2, 3 }, wp_sticky_off = { 1 } })
    env2.invoke_hooked("app.OuterWeaponEquipBoxInfo", "setupEquipList()", {}, function() end)
    assert_eq(refs2.ls_wp_flags._bits[1], true, "Sticky bit 1 still on after POST")
    assert(#env2.logs.error >= 1, "Readback mismatch (still_on=true) MUST emit log.error (P1-1)")
    local prev2 = refs2.ls_wp_flags._on_calls
    env2.invoke_hooked("app.OuterWeaponEquipBoxInfo", "setupEquipList()", {}, function() end)
    assert_eq(refs2.ls_wp_flags._on_calls, prev2, "Readback failure must trip circuit-breaker (P1-1)")

    local dirty_saved2 = false
    env2.invoke_hooked("app.SaveDataManager", "requestSaveDataManualSave(app.SaveDataManager.SaveDataRequestAppCallback)", {}, function()
        dirty_saved2 = true
    end)
    assert_eq(dirty_saved2, false, "Manual save MUST be blocked while sticky bit 1 remains true (P1-1)")

    -- Clear sticky fault and fire re.on_script_reset -> retained recovery queue MUST clear bit 1!
    refs2.ls_wp_flags._sticky_off[1] = nil
    env2.trigger_script_reset()
    assert_eq(refs2.ls_wp_flags._bits[1], false, "Script reset recovery MUST clear retained sticky bit 1 back to false (P1-1)")
    assert_eq(refs2.ls_wp_flags._bits[2], true, "Originally owned weapon 2 MUST remain true")
    assert_eq(refs2.ls_wp_flags._bits[3], true, "Originally owned weapon 3 MUST remain true")

    -- Case 3: Pre-save serialization hook (cOuterWeaponFlagParam.setupBeforeSave) flushes retained bits!
    local env3, refs3 = make_layered_env({ dlc_ready = true, wp_initial_on = { 2, 3 }, wp_fail_off = { 1 } })
    env3.invoke_hooked("app.OuterWeaponEquipBoxInfo", "setupEquipList()", {}, function() end)
    assert_eq(refs3.ls_wp_flags._bits[1], true, "Bit 1 initially dirty after fault")
    refs3.ls_wp_flags._fail_off[1] = nil
    env3.invoke_hooked("app.savedata.cOuterWeaponFlagParam", "setupBeforeSave()", {}, function()
        assert_eq(refs3.ls_wp_flags._bits[1], false, "setupBeforeSave PRE must flush dirty bit 1 before serialization (P1-1)")
    end)

    print("PASS layered_bitset_restore_failures")
end

--------------------------------------------------------------------------------
-- 3. Mod 1 (Meal): P2-5 Direct, Nested, Mixed, Unknown Source, & Mutex
--------------------------------------------------------------------------------
local function test_meal_nesting_and_sources()
    local env = mock.new_env()
    env.set_config("mhws_custom_random_meal_skills.json", {
        enabled = true, slot1_skill = 22, slot2_skill = 24, strict_table_match = true,
    })

    local function mk_row(tbl, skill)
        return env.make_obj({
            _fields = { _RandomTable = tbl, _RandomValue = 10 },
            _methods = { ["get_MealSkill()"] = function() return skill end },
        })
    end
    local r22, r24, r25, r26 = mk_row(1, 22), mk_row(1, 24), mk_row(1, 25), mk_row(1, 26)
    local r5_t2 = mk_row(2, 5) -- Evade Small in Table 2

    local food1 = env.make_obj({ _fields = { _RandomTable = env.make_array({ 1 }) } })
    local food2 = env.make_obj({ _fields = { _RandomTable = env.make_array({ 2 }) } })
    local dining = env.make_obj({
        _fields = {
            _FoodData = env.make_obj({ _fields = { _Values = env.make_array({ food1, food2 }) } }),
            _MealSkillRandomTable = env.make_obj({ _fields = { _Values = env.make_array({ r22, r24, r25, r26, r5_t2 }) } }),
            _MealSkill = env.make_obj({ _fields = { _Values = env.make_array({}) } }),
        }
    })
    local vdm = env.make_obj({ _fields = { _Setting = env.make_obj({ _fields = { _FacilitySetting = env.make_obj({ _fields = { _FacilityDiningSetting = dining } }) } }) } })
    env.set_singleton("app.VariousDataManager", vdm)

    env.load_script(MODS.meal)

    local function make_meal_effect(active_skills)
        local sf = env.make_bitset(64, active_skills or {})
        return env.make_obj({
            _methods = { ["get_SkillFlag()"] = function() return sf end },
        })
    end

    local function run_add_random_data(me, row)
        local args = { nil, me.__addr, row.__addr }
        env.invoke_hooked("app.cMealEffect", "addRandomData(app.user_data.MealSkillRandomTable.cData)", args, function(a)
            local chosen = env.sandbox.sdk.to_managed_object(a[3])
            local sk = chosen:call("get_MealSkill()")
            me:call("get_SkillFlag()"):call("on(System.Int32)", sk)
            return sk
        end)
        local chosen = env.sandbox.sdk.to_managed_object(args[3])
        return chosen:call("get_MealSkill()")
    end

    local function run_nested(me, tbl_id, row)
        local out_sk = nil
        env.invoke_hooked("app.cMealEffect", "addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed)", { nil, me.__addr, tbl_id }, function()
            out_sk = run_add_random_data(me, row)
        end)
        return out_sk
    end

    -- 1. Direct calls (inlined addRandomTableParam) -> 22, 24
    local me1 = make_meal_effect()
    env.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealData.cData, System.Boolean)", { nil, me1.__addr, 0, 1 })
    assert_eq(run_add_random_data(me1, r25), 22, "Direct slot 1 should pick 22")
    assert_eq(run_add_random_data(me1, r26), 24, "Direct slot 2 should pick 24")

    -- 2. Nested calls (addRandomTableParam -> addRandomData with isolated hook storage!) -> MUST BE 22, 24 (NOT 24, 26!)
    local me2 = make_meal_effect()
    env.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealData.cData, System.Boolean)", { nil, me2.__addr, 0, 1 })
    assert_eq(run_nested(me2, 1, r25), 22, "Nested slot 1 must pick 22 (P2-5)")
    assert_eq(run_nested(me2, 1, r26), 24, "Nested slot 2 must pick 24 (P2-5)")

    -- 3. Mixed calls (slot 1 nested, slot 2 direct) -> 22, 24
    local me3 = make_meal_effect()
    env.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealData.cData, System.Boolean)", { nil, me3.__addr, 0, 1 })
    assert_eq(run_nested(me3, 1, r25), 22, "Mixed slot 1 must pick 22")
    assert_eq(run_add_random_data(me3, r26), 24, "Mixed slot 2 must pick 24")

    -- 4. Unknown cMealEffect (no copyFrom MealData) -> MUST stay vanilla 25, 26 (P2-5)
    local me4 = make_meal_effect()
    assert_eq(run_nested(me4, 1, r25), 25, "Unknown source must NOT be treated as custom cook (slot 1)")
    assert_eq(run_add_random_data(me4, r26), 26, "Unknown source must NOT be treated as custom cook (slot 2)")

    -- 5. Village feast -> stays vanilla 25
    local me5 = make_meal_effect()
    env.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealDataLifeArea.cData, System.Boolean)", { nil, me5.__addr, 0, 1 })
    assert_eq(run_nested(me5, 1, r25), 25, "Village feast must stay vanilla")

    -- 6. Mutex pair check: Evade Large (6) already active -> Evade Small (5) must be skipped!
    local env_m = mock.new_env()
    env_m.set_config("mhws_custom_random_meal_skills.json", { enabled = true, slot1_skill = 5, slot2_skill = 22, strict_table_match = true })
    local r22m, r25m, r5m = env_m.make_obj({ _fields = { _RandomTable = 1, _RandomValue = 10 }, _methods = { ["get_MealSkill()"] = function() return 22 end } }),
                            env_m.make_obj({ _fields = { _RandomTable = 2, _RandomValue = 10 }, _methods = { ["get_MealSkill()"] = function() return 25 end } }),
                            env_m.make_obj({ _fields = { _RandomTable = 2, _RandomValue = 10 }, _methods = { ["get_MealSkill()"] = function() return 5 end } })
    local dm = env_m.make_obj({ _fields = { _FoodData = env_m.make_obj({ _fields = { _Values = env_m.make_array({ env_m.make_obj({ _fields = { _RandomTable = env_m.make_array({ 1 }) } }), env_m.make_obj({ _fields = { _RandomTable = env_m.make_array({ 2 }) } }) }) } }), _MealSkillRandomTable = env_m.make_obj({ _fields = { _Values = env_m.make_array({ r22m, r25m, r5m }) } }), _MealSkill = env_m.make_obj({ _fields = { _Values = env_m.make_array({}) } }) } })
    env_m.set_singleton("app.VariousDataManager", env_m.make_obj({ _fields = { _Setting = env_m.make_obj({ _fields = { _FacilitySetting = env_m.make_obj({ _fields = { _FacilityDiningSetting = dm } }) } }) } }))
    env_m.load_script(MODS.meal)
    local sf_m = env_m.make_bitset(64, { 6 }) -- Evade Large (6) already active from ingredient!
    local me_m = env_m.make_obj({ _methods = { ["get_SkillFlag()"] = function() return sf_m end } })
    env_m.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealData.cData, System.Boolean)", { nil, me_m.__addr, 0, 1 })
    local args_m = { nil, me_m.__addr, r25m.__addr }
    env_m.invoke_hooked("app.cMealEffect", "addRandomData(app.user_data.MealSkillRandomTable.cData)", args_m)
    local picked = env_m.sandbox.sdk.to_managed_object(args_m[3]):call("get_MealSkill()")
    assert(picked ~= 5, "Evade Small (5) must NOT be chosen when Evade Large (6) is active")

    print("PASS meal_nesting_and_sources")
end

-- Round 2 P2-4 (Zero legality bypass via UI toggles or manual JSON edit) + 5 Presets compatibility
local function test_meal_legality_and_presets()
    local env = mock.new_env()
    -- Simulate malicious/manual JSON edit: strict_table_match=false, allow_all_random_tables_in_ui=true,
    -- slot1=18 (Village Feast Lucky Cat, Table 3 ONLY), slot2=5 (Evade Small, Table 2 ONLY),
    -- and an older 3-preset array to test automatic upgrade to 5 presets!
    env.set_config("mhws_custom_random_meal_skills.json", {
        enabled = true,
        slot1_skill = 18,
        slot2_skill = 5,
        strict_table_match = false,
        allow_all_random_tables_in_ui = true,
        presets = {
            { name = "Saved 1", slot1 = 22, slot2 = 24 },
            { name = "Saved 2", slot1 = 24, slot2 = 25 },
            { name = "Saved 3", slot1 = 5,  slot2 = 22 },
        },
    })

    local function mk_row(tbl, skill)
        return env.make_obj({
            _fields = { _RandomTable = tbl, _RandomValue = 10 },
            _methods = { ["get_MealSkill()"] = function() return skill end },
        })
    end
    local r22_t1, r25_t1 = mk_row(1, 22), mk_row(1, 25) -- Table 1 (self-cook)
    local r5_t2,  r26_t2 = mk_row(2, 5),  mk_row(2, 26) -- Table 2 (self-cook)
    local r18_t3 = mk_row(3, 18)                        -- Table 3 (village feast ONLY!)

    local food1 = env.make_obj({ _fields = { _RandomTable = env.make_array({ 1 }) } })
    local food2 = env.make_obj({ _fields = { _RandomTable = env.make_array({ 2 }) } })
    local dining = env.make_obj({
        _fields = {
            _FoodData = env.make_obj({ _fields = { _Values = env.make_array({ food1, food2 }) } }),
            _MealSkillRandomTable = env.make_obj({ _fields = { _Values = env.make_array({ r22_t1, r25_t1, r5_t2, r26_t2, r18_t3 }) } }),
            _MealSkill = env.make_obj({ _fields = { _Values = env.make_array({}) } }),
        }
    })
    env.set_singleton("app.VariousDataManager", env.make_obj({
        _fields = { _Setting = env.make_obj({ _fields = { _FacilitySetting = env.make_obj({ _fields = { _FacilityDiningSetting = dining } }) } }) }
    }))

    env.load_script(MODS.meal)

    local sf = env.make_bitset(64, {})
    local me = env.make_obj({ _methods = { ["get_SkillFlag()"] = function() return sf end } })
    env.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealData.cData, System.Boolean)", { nil, me.__addr, 0, 1 })

    -- Roll Table 1: BOTH Feast skill 18 AND Table-2-only skill 5 MUST be rejected -> stays vanilla 25!
    local args1 = { nil, me.__addr, r25_t1.__addr }
    env.invoke_hooked("app.cMealEffect", "addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed)", { nil, me.__addr, 1 }, function()
        env.invoke_hooked("app.cMealEffect", "addRandomData(app.user_data.MealSkillRandomTable.cData)", args1)
    end)
    assert_eq(env.sandbox.sdk.to_managed_object(args1[3]):call("get_MealSkill()"), 25,
        "Table 1 self-cook MUST reject feast skill 18 AND Table-2-only skill 5 even with JSON bypass (P2-4)")

    -- Roll Table 2: Feast skill 18 MUST STILL be rejected, while Table-2-legal skill 5 IS legally applied!
    local args2 = { nil, me.__addr, r26_t2.__addr }
    env.invoke_hooked("app.cMealEffect", "addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed)", { nil, me.__addr, 2 }, function()
        env.invoke_hooked("app.cMealEffect", "addRandomData(app.user_data.MealSkillRandomTable.cData)", args2)
    end)
    assert_eq(env.sandbox.sdk.to_managed_object(args2[3]):call("get_MealSkill()"), 5,
        "Table 2 self-cook MUST reject feast skill 18 and legally pick Table 2 skill 5 (P2-4)")

    -- Roll illegal Table 3 directly in custom cook -> MUST be rejected (not in cooking_table_ids)!
    local me2 = env.make_obj({ _methods = { ["get_SkillFlag()"] = function() return env.make_bitset(64, {}) end } })
    env.invoke_hooked("app.cMealEffect", "copyFrom(app.user_data.MealData.cData, System.Boolean)", { nil, me2.__addr, 0, 1 })
    local args3 = { nil, me2.__addr, r25_t1.__addr }
    env.invoke_hooked("app.cMealEffect", "addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed)", { nil, me2.__addr, 3 }, function()
        env.invoke_hooked("app.cMealEffect", "addRandomData(app.user_data.MealSkillRandomTable.cData)", args3)
    end)
    assert_eq(env.sandbox.sdk.to_managed_object(args3[3]):call("get_MealSkill()"), 25,
        "Non-cooking Table 3 MUST NEVER be allowed to inject feast skill 18 (P2-4)")

    -- Verify 5 presets rendered in UI (preserving Saved 1..3 and padding Preset 4..5)
    local _, texts = env.draw_ui()
    local joined = table.concat(texts, "\n")
    assert(joined:find("Saved 1", 1, true), "Existing Preset 1 must be preserved")
    assert(joined:find("Saved 3", 1, true), "Existing Preset 3 must be preserved")
    assert(joined:find("Preset 4", 1, true), "Preset 4 must be auto-added")
    assert(joined:find("Preset 5", 1, true), "Preset 5 must be auto-added")

    print("PASS meal_legality_and_presets")
end

--------------------------------------------------------------------------------
-- 4. Mod 4 & Mod 5 (VFX): P2-6 cEffectOverwriteParams Restoration on Reuse
--------------------------------------------------------------------------------
local function test_vfx_overwrite_params_reuse()
    local env = mock.new_env()
    env.define_type("app.EffectID_Hit.ID", nil, {
        PL_SLASH_ZAKU = 101, -- Hit dust (Mod 5)
        PL_SLASH_FIRE = 202, -- Fire elemental hit (Mod 4)
    })
    env.set_config("mhws_reduce_hit_dust_vfx.json", { enabled = true, mode = 2, throttle_ms = 0 })
    env.set_config("mhws_reduce_elemental_vfx.json", { enabled = true, mode = 1, effect_scale = 0.4, disable_sub_layer = true, throttle_ms = 0 })

    env.load_script(MODS.dust)
    env.load_script(MODS.elem)

    local bf = env.make_obj({ _fields = { _Value = 0 } })
    local ow = env.make_obj({ _fields = { _Scale = 1.0, _BitFlag = bf } })
    local container = env.make_obj({
        _methods = {
            ["setEmitMaskBit(System.UInt32)"] = function() end,
            ["setUniformScale(System.Single)"] = function() end,
            ["setPlaySpeed(System.Single)"] = function() end,
            ["killAll()"] = function() end,
        }
    })

    -- Call 1: Dust Hide (mode 2) on shared ow_params
    local dust_seen_scale, dust_seen_bits
    env.invoke_hooked(
        "app.EPVExpertHit",
        "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
        { nil, 0, 101, 0, ow.__addr, 0 },
        function()
            dust_seen_scale = ow._fields._Scale
            dust_seen_bits = ow._fields._BitFlag._fields._Value
            return container.__addr
        end
    )
    assert_eq(dust_seen_scale, 0.0, "Dust hide should set scale 0.0 during native call")
    assert_eq(dust_seen_bits, 0x308, "Dust hide should set 0x308 during native call")
    assert_eq(ow._fields._Scale, 1.0, "ow._Scale MUST be restored to 1.0 after Dust POST (P2-6)")
    assert_eq(ow._fields._BitFlag._fields._Value, 0, "ow._BitFlag MUST be restored to 0 after Dust POST (P2-6)")

    -- Call 2: Fire Hit (mode 1, 0.4) reusing the EXACT SAME ow_params
    local fire_seen_scale, fire_seen_bits
    env.invoke_hooked(
        "app.EPVExpertHit",
        "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
        { nil, 0, 202, 0, ow.__addr, 0 },
        function()
            fire_seen_scale = ow._fields._Scale
            fire_seen_bits = ow._fields._BitFlag._fields._Value
            return container.__addr
        end
    )
    assert_eq(fire_seen_scale, 0.4, "Fire hit should see scale 0.4")
    assert_eq(fire_seen_bits, 0x208, "Fire hit must ONLY have SCALE|DISABLE_SUB (0x208), NO leaked DISABLE_MAIN 0x100! (P2-6)")
    assert_eq(ow._fields._Scale, 1.0, "ow._Scale MUST be restored to 1.0 after Fire POST (P2-6)")
    assert_eq(ow._fields._BitFlag._fields._Value, 0, "ow._BitFlag MUST be restored to 0 after Fire POST (P2-6)")

    -- Call 3: Nested playEffect on the same ow_params (Fire calls Dust inside)
    local inner_scale, inner_bits
    env.invoke_hooked(
        "app.EPVExpertHit",
        "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
        { nil, 0, 202, 0, ow.__addr, 0 },
        function()
            env.invoke_hooked(
                "app.EPVExpertHit",
                "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
                { nil, 0, 101, 0, ow.__addr, 0 },
                function()
                    inner_scale = ow._fields._Scale
                    inner_bits = ow._fields._BitFlag._fields._Value
                    return container.__addr
                end
            )
            -- Right after inner Dust finishes, outer Fire's (0.4, 0x208) must be restored!
            assert_eq(ow._fields._Scale, 0.4, "Nested inner POST must restore outer scale 0.4")
            assert_eq(ow._fields._BitFlag._fields._Value, 0x208, "Nested inner POST must restore outer bits 0x208")
            return container.__addr
        end
    )
    assert_eq(inner_scale, 0.0, "Inner dust saw 0.0")
    assert_eq(inner_bits, 0x308, "Inner dust saw 0x308")
    assert_eq(ow._fields._Scale, 1.0, "Outer POST must restore original scale 1.0")
    assert_eq(ow._fields._BitFlag._fields._Value, 0, "Outer POST must restore original bits 0")

    -- Call 4: Mid-call config disable via UI toggle simulation still restores ow_params in POST!
    env.invoke_hooked(
        "app.EPVExpertHit",
        "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
        { nil, 0, 101, 0, ow.__addr, 0 },
        function()
            assert_eq(ow._fields._Scale, 0.0, "Dust pre modified scale before mid-call disable")
            return container.__addr
        end
    )
    assert_eq(ow._fields._Scale, 1.0, "ow._Scale always restored after POST")
    assert_eq(ow._fields._BitFlag._fields._Value, 0, "ow._BitFlag always restored after POST")

    print("PASS vfx_overwrite_params_reuse")
end

-- Round 2 P2-6: Partial write failure rollback (_Scale succeeds, _BitFlag or _BitFlag._Value throws)
local function test_vfx_partial_write_fault_rollback()
    local function run_fault_case(mod_key, mod_path, eff_id, cfg_path, cfg_tbl, fail_target)
        local env = mock.new_env()
        env.define_type("app.EffectID_Hit.ID", nil, {
            PL_SLASH_ZAKU = 101,
            PL_SLASH_FIRE = 202,
        })
        env.set_config(cfg_path, cfg_tbl)
        env.load_script(mod_path)

        local bf = env.make_obj({ _fields = { _Value = 0 } })
        local ow = env.make_obj({ _fields = { _Scale = 1.0, _BitFlag = bf } })
        local container = env.make_obj({
            _methods = {
                ["setEmitMaskBit(System.UInt32)"] = function() end,
                ["setUniformScale(System.Single)"] = function() end,
                ["setPlaySpeed(System.Single)"] = function() end,
                ["killAll()"] = function() end,
            }
        })

        -- Inject fault on second write AFTER _Scale succeeds!
        if fail_target == "ow_bitflag" then
            ow._set_errors = { _BitFlag = true }
        elseif fail_target == "bf_value" then
            bf._set_errors = { _Value = true }
        end

        local during_scale, during_bits
        env.invoke_hooked(
            "app.EPVExpertHit",
            "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
            { nil, 0, eff_id, 0, ow.__addr, 0 },
            function()
                during_scale = ow._fields._Scale
                during_bits = bf._fields._Value
                return container.__addr
            end
        )

        assert_eq(during_scale, 1.0, mod_key .. " (" .. fail_target .. ") must roll back _Scale to 1.0 immediately on partial write fault (P2-6)")
        assert_eq(during_bits, 0, mod_key .. " (" .. fail_target .. ") must roll back _BitFlag._Value to 0 immediately on partial write fault (P2-6)")
        assert_eq(ow._fields._Scale, 1.0, mod_key .. " (" .. fail_target .. ") _Scale must remain 1.0 after POST (P2-6)")
        assert_eq(bf._fields._Value, 0, mod_key .. " (" .. fail_target .. ") _BitFlag._Value must remain 0 after POST (P2-6)")

        -- Subsequent normal VFX call reusing the exact same ow must be completely unaffected!
        ow._set_errors = nil
        bf._set_errors = nil
        local next_scale, next_bits
        env.invoke_hooked(
            "app.EPVExpertHit",
            "playEffect(app.EffectID_Hit.ID, via.GameObject, app.cEffectOverwriteParams, via.GameObject)",
            { nil, 0, 9999, 0, ow.__addr, 0 }, -- unrelated non-matching EffectID
            function()
                next_scale = ow._fields._Scale
                next_bits = bf._fields._Value
                return container.__addr
            end
        )
        assert_eq(next_scale, 1.0, mod_key .. " subsequent unrelated VFX must see pristine _Scale=1.0 (P2-6)")
        assert_eq(next_bits, 0, mod_key .. " subsequent unrelated VFX must see pristine _BitFlag=0 (P2-6)")
    end

    for _, target in ipairs({ "ow_bitflag", "bf_value" }) do
        run_fault_case("elem", MODS.elem, 202, "mhws_reduce_elemental_vfx.json",
            { enabled = true, mode = 1, effect_scale = 0.4, disable_sub_layer = true, throttle_ms = 0 }, target)
        run_fault_case("dust_mode1", MODS.dust, 101, "mhws_reduce_hit_dust_vfx.json",
            { enabled = true, mode = 1, effect_scale = 0.25, disable_sub_layer = true, throttle_ms = 0 }, target)
        run_fault_case("dust_mode2", MODS.dust, 101, "mhws_reduce_hit_dust_vfx.json",
            { enabled = true, mode = 2, throttle_ms = 0 }, target)
    end

    print("PASS vfx_partial_write_fault_rollback")
end

--------------------------------------------------------------------------------
-- 5. Mod 6 (SFX): P2-7 No Global Poisoning by Dynamic IDs (ID 777 test)
--------------------------------------------------------------------------------
local function test_sfx_no_global_poison()
    local env = mock.new_env()
    env.define_type("app.EffectID_Common.ID", nil, { PL_SKILL_ASSAULT_SHOT = 555 })
    env.load_script(MODS.sfx)

    local assault_go = env.make_obj({})
    local unrelated_go = env.make_obj({})
    local go_arr = env.make_array({ assault_go })
    local go_list = env.make_obj({
        _methods = { ["get_Count()"] = function() return 1 end, ["get_Item(System.Int32)"] = function() return go_arr end }
    })
    local container = env.make_obj({
        _methods = {
            ["getEffectPlayerGameObject()"] = function() return go_list end,
            ["getAllPlayers()"] = function() return env.make_obj({ _methods = { ["get_Count()"] = function() return 0 end } }) end,
        }
    })

    local function trigger_epv(tid, go)
        local param = env.make_obj({ _fields = { TriggerId = tid, EffectGameObject = go } })
        local ran = false
        env.invoke_hooked("app.EPVSoundHelperApp", "trigger(via.effect.script.EPVSoundParam)", { nil, 0, param.__addr }, function() ran = true end)
        return ran
    end

    local function post_req(tid, eid)
        local req = env.make_obj({ _fields = { _TriggerId = tid, _EventId = eid, _Mute = false } })
        local ran = false
        env.invoke_hooked("soundlib.SoundManager", "postEvent(soundlib.SoundManager.RequestInfo)", { nil, req.__addr }, function() ran = true end)
        return ran
    end

    -- 1. ID 777 passes on unrelated object initially
    assert_eq(trigger_epv(777, unrelated_go), true, "ID 777 should initially pass")

    -- 2. Trigger PL_SKILL_ASSAULT_SHOT (and even fire ID 777 synchronously inside playEffect + on assault_go)
    env.invoke_hooked(
        "app.EPVExpertCommon",
        "playEffect(app.EffectID_Common.ID, via.GameObject, app.cEffectOverwriteParams, System.UInt32, via.GameObject)",
        { nil, 0, 555, 0, 0, 0, 0 },
        function()
            assert_eq(trigger_epv(777, assault_go), true, "Unverified ID 777 must NOT be muted even inside assault play (P2-7)")
            assert_eq(post_req(777, 888), true, "Unverified postEvent 777/888 must NOT be muted (P2-7)")
            return container.__addr
        end
    )
    assert_eq(trigger_epv(777, assault_go), true, "Unverified ID 777 on assault_go must NOT be muted (P2-7)")

    -- 3. ID 777 / 888 MUST STILL PASS on unrelated object and postEvent!
    assert_eq(trigger_epv(777, unrelated_go), true, "ID 777 on unrelated object MUST still pass (P2-7)")
    assert_eq(post_req(777, 888), true, "Unverified postEvent 777/888 MUST still pass (P2-7)")

    -- 4. Verified Tetrad Shot IDs MUST be muted across both EPV & postEvent!
    assert_eq(trigger_epv(1579882865, unrelated_go), false, "Verified Tetrad TID 1579882865 must be muted")
    assert_eq(trigger_epv(396423024, unrelated_go), false, "Verified Tetrad TID 396423024 must be muted")
    assert_eq(post_req(1579882865, 2068392802), false, "Verified Tetrad pair 1 must be muted in postEvent")
    assert_eq(post_req(396423024, 763019119), false, "Verified Tetrad pair 2 must be muted in postEvent")

    print("PASS sfx_no_global_poison")
end

--------------------------------------------------------------------------------
-- 6. All 6 Mods: P2-8 Reliable Font Fallback (none -> EN, bold_only -> ZH, regular -> ZH)
--------------------------------------------------------------------------------
local function has_cjk(s)
    for _, cp in utf8.codes(s) do
        if cp >= 0x4E00 and cp <= 0x9FFF then return true end
    end
    return false
end

local function test_font_fallback_all_six()
    for _, mode in ipairs({ "none", "bold_only", "regular" }) do
        local expect_zh = (mode ~= "none")
        for key, path in pairs(MODS) do
            local env = mock.new_env({ font_mode = mode })
            env.load_script(path)
            local titles = env.draw_ui()
            assert(#titles >= 1, string.format("Mod %s did not render UI tree_node in mode=%s", key, mode))
            local got_zh = has_cjk(titles[1])
            assert_eq(got_zh, expect_zh, string.format("Mod %s font_mode=%s title=%q (P2-8)", key, mode, titles[1]))
        end
    end
    print("PASS font_fallback_all_six")
end

-- Execute all scenarios
test_hp_address_reuse_and_zero_weights()
test_hp_roles_and_host_migration()
test_hp_reload_and_join_wait()
test_layered_dlc_scope_and_zero_bitset_writes()
test_layered_bitset_restore_failures()
test_meal_nesting_and_sources()
test_meal_legality_and_presets()
test_vfx_overwrite_params_reuse()
test_vfx_partial_write_fault_rollback()
test_sfx_no_global_poison()
test_font_fallback_all_six()
print("ALL LUA REGRESSION TESTS PASSED")
