local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local function none(what) for key, action in pairs(overrides) do if action:find("Answer") then error(what .. ": " .. key, 2) end end end
local function hint() local h = WoWForeverAccessibilityQuestHint return h.shown and h.text.text or nil end
local function last() return did[#did] end
local function expect(key, what) local before = #did press(key) eq(#did, before + (what and 1 or 0), key .. " once") if what then eq(last(), what, key) end end
local function badge(atlas) for _, f in ipairs(frames) do if f.icon and f.icon.atlas == atlas then return f.shown end end end
local A, B = "gamepad-xbox1-buttona-normal", "gamepad-xbox1-buttonb-normal"
fire("ADDON_LOADED", "WoWForeverAccessibility") fire("PLAYER_ENTERING_WORLD") WoWForeverAccessibilitySettings:Hide()
-- controller mode off, no controller: nothing to say, but quest windows answer
tick(2) none("no window") eq(WoWForeverAccessibilityOffer.shown, false, "no controller, no offer") eq(temp.instantQuestText, "1", "Accept ready at once")
questOpen("Detail") eq(badge(A), true, "A on Accept") eq(badge(B), true, "B on Decline") eq(hint(), nil, "nothing to scroll") expect("PAD1", "accept") expect("PAD2", "decline")
-- held from before: letting go answers nothing
questOpen(nil) held.PAD1 = true questOpen("Detail") local before = #did WoWForeverAccessibilityAnswer:Click("PAD1", true) held.PAD1 = nil eq(#did, before, "release")
QuestFrameAcceptButton.disabled = true tick(0.1) eq(badge(A), false, "not yet") expect("PAD1") QuestFrameAcceptButton.disabled = nil
autoQuest = true tick(0.1) expect("PAD2") autoQuest = false
QuestDetailScrollFrame.range = 500 tick(0.1) eq(hint(), "D-pad: scroll", "long text") press("PADDDOWN") eq(QuestDetailScrollFrame.at, 100, "down") press("PADDUP") eq(QuestDetailScrollFrame.at, 0, "up")
-- a PvP quest asks first
pvpQuest = true expect("PAD1", "accept") expect("PAD2") eq(answers[#answers], "CONFIRM_ACCEPT_PVP_QUEST No", "no") expect("PAD1", "accept") expect("PAD1") eq(answers[#answers], "CONFIRM_ACCEPT_PVP_QUEST Yes", "yes") pvpQuest = false
-- continue
questOpen("Progress") expect("PAD1", "continue") expect("PAD2", "goodbye") QuestFrameCompleteButton.disabled = true tick(0.1) assert(hint():find("Not finished")) expect("PAD1")
-- complete: no reward to choose, one, and several
questOpen("Reward") expect("PAD1", "complete 0") rewards(1) tick(0.1) expect("PAD1", "complete 0") rewards(3) QuestRewardScrollFrame.range = 500 tick(0.1)
eq(badge(A), false, "no A before a choice") assert(hint():find("choose a reward first")) expect("PAD1") eq(QuestInfoFrame.itemChoice, 0, "nothing picked by A")
press("PADDDOWN") eq(QuestInfoFrame.itemChoice, 1, "first") eq(badge(A), true, "A now") press("PADDRIGHT") press("PADDRIGHT") press("PADDRIGHT") eq(QuestInfoFrame.itemChoice, 3, "last") eq(QuestRewardScrollFrame.at > 0, true, "in view") press("PADDLEFT") expect("PAD1", "complete 2") expect("PAD2", "close")
-- lists of quests and conversations
questOpen("Greeting") expect("PAD1", "title 1") press("PADDDOWN") expect("PAD1", "title 2") for _ = 1, 4 do press("PADDDOWN") end expect("PAD1", "title 3") expect("PAD2", "greeting goodbye") questOpen(nil) questOpen("Greeting") expect("PAD1", "title 1")
questOpen(nil) none("closed") eq(hint(), nil, "no hint") eq(badge(A), false, "no badge")
GossipFrame.shown = true tick(0.1) expect("PAD1", "gossip 1") press("PADDDOWN") eq(gossipAt, 2, "in view") expect("PAD1", "gossip 2") expect("PAD2", "gossip goodbye") GossipFrame.shown = false tick(0.1) none("closed too")
-- combat
questOpen("Detail") fire("PLAYER_REGEN_DISABLED") combat = true tick(0.2) none("combat") eq(badge(A), false, "nothing promised") combat = false tick(0.1) expect("PAD1", "accept")
-- controller mode is off, with a controller: says so, and A turns it on
pads = { 1 } tick(0.5) eq(WoWForeverAccessibilityOffer.shown, false, "not over a quest") questOpen(nil) eq(WoWForeverAccessibilityOffer.shown, true, "asks") eq(overrides.PAD1, nil, "a jump isn't an answer") tick(1.2)
press("PAD2") eq(WoWForeverAccessibilityOffer.shown, false, "not now") eq(WoWForeverAccessibilityNotice.shown, true, "but still says so") none("keys back")
WoWForeverAccessibilityNotice.scripts.OnClick() tick(1.5) press("PAD1") eq(reloads, 1, "reload") eq(padUI, true, "on") tick(1) none("done") eq(WoWForeverAccessibilityOffer.shown, false, "gone") eq(WoWForeverAccessibilityNotice.shown, false, "line gone")
-- controller mode on: the game answers, LB and RB scroll
uiFocus = true questOpen("Detail") tick(1) eq(overrides.PAD1, nil, "the game's A") eq(overrides.PADDUP, nil, "and D-pad") eq(hint(), "LB / RB: scroll", "scroll hint") QuestDetailScrollFrame.at = 0 press("PADRSHOULDER") eq(QuestDetailScrollFrame.at, 100, "RB") press("PADLSHOULDER") eq(QuestDetailScrollFrame.at, 0, "LB") QuestDetailScrollFrame.range = 0 tick(0.1) none("nothing to scroll")
-- and if the window didn't get the buttons
uiFocus = false tick(1) expect("PAD1", "accept") expect("PAD2", "decline") eq(WoWForeverAccessibilityHeader:GetAttribute("wheel"), 0, "no wheel") questOpen(nil) tick(0.2) eq(overrides.PADFORWARD, "CLICK WoWForeverAccessibilityMenu:toggle", "menu back")
-- off
padUI = false questOpen("Detail") ns.Set("yButton", false) tick(0.2) none("buttons off") eq(temp.instantQuestText, nil, "setting back") ns.Set("yButton", true) tick(0.2) expect("PAD1", "accept") SlashCmdList.WFACCESS("off") tick(0.2) none("addon off") eq(temp.instantQuestText, nil, "setting back") eq(WoWForeverAccessibilityOffer.shown, false, "no offer")
