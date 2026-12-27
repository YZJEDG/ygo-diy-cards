--灵征龙-天枢织界者
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_DRAGON),2,2,s.lcheck)
	--1: Link Summon -> 2 different-Attribute Pendulums from Deck (1 to Extra face-up, 1 to PZONE)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOEXTRA)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id+1000)
	e1:SetCondition(s.lkcon)
	e1:SetTarget(s.lktg)
	e1:SetOperation(s.lkop)
	c:RegisterEffect(e1)
	--2: Quick swap field Lingzhenglong with different-Attribute PZONE/Extra(face-up)/banished Pendulum
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+2000)
	e2:SetTarget(s.swtg)
	e2:SetOperation(s.swop)
	c:RegisterEffect(e2)
	--3: when a card leaves your PZONE by effect -> draw 1
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+3000)
	e3:SetCondition(s.drcon)
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
end
function s.lcheck(g)
	return g:IsExists(Card.IsLinkType,1,nil,TYPE_PENDULUM)
end
function s.lkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.lkfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
function s.lktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.lkfilter,tp,LOCATION_DECK,0,nil)
	if chk==0 then return (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		and g:GetClassCount(Card.GetAttribute)>=2 end
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,1,tp,LOCATION_DECK)
end
function s.lkop(e,tp,eg,ep,ev,re,r,rp)
	if not (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then return end
	local g=Duel.GetMatchingGroup(s.lkfilter,tp,LOCATION_DECK,0,nil)
	if g:GetClassCount(Card.GetAttribute)<2 then return end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,3))
	local sg=g:SelectSubGroup(tp,aux.dabcheck,false,2,2)
	if sg and #sg==2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local pc=sg:Select(tp,1,1,nil):GetFirst()
		sg:RemoveCard(pc)
		if Duel.MoveToField(pc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) then
			Duel.SendtoExtraP(sg,tp,REASON_EFFECT)
		end
	end
end
function s.swfilter1(c,e,tp,lc)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
		and Duel.IsExistingTarget(s.swfilter2,tp,LOCATION_PZONE+LOCATION_EXTRA+LOCATION_REMOVED,0,1,nil,e,tp,lc,c:GetAttribute(),c)
end
function s.swfilter2(c,e,tp,lc,attr,mc)
	if not (c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM)) then return false end
	if c:GetAttribute()==attr then return false end
	local zone=lc:GetLinkedZone(tp)&0x1f
	if zone==0 then return false end
	if c:IsLocation(LOCATION_EXTRA) then
		return Duel.GetLocationCountFromEx(tp,tp,mc,c,zone)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
	else
		return Duel.GetMZoneCount(tp,mc,tp,LOCATION_REASON_TOFIELD,zone)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
	end
end
function s.swtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local lc=e:GetHandler()
	if chkc then return false end
	if chk==0 then return Duel.IsExistingTarget(s.swfilter1,tp,LOCATION_MZONE,0,1,nil,e,tp,lc) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g1=Duel.SelectTarget(tp,s.swfilter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp,lc)
	local mc=g1:GetFirst()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g2=Duel.SelectTarget(tp,s.swfilter2,tp,LOCATION_PZONE+LOCATION_EXTRA+LOCATION_REMOVED,0,1,1,nil,e,tp,lc,mc:GetAttribute(),mc)
	e:SetLabelObject(mc)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g2,1,0,0)
end
function s.swop(e,tp,eg,ep,ev,re,r,rp)
	local lc=e:GetHandler()
	local mc=e:GetLabelObject()
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if not mc or #tg<2 then return end
	local sc=tg:Filter(function(c) return c~=mc end,nil):GetFirst()
	if not sc or not mc:IsRelateToEffect(e) or not sc:IsRelateToEffect(e) then return end
	local placed=false
	if mc:IsType(TYPE_PENDULUM) and not mc:IsForbidden()
		and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then
		placed=Duel.MoveToField(mc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	elseif mc:IsType(TYPE_PENDULUM) and not mc:IsForbidden() then
		placed=Duel.SendtoExtraP(mc,tp,REASON_EFFECT)>0
	end
	if placed and lc:IsRelateToEffect(e) and lc:IsFaceup() then
		local zone=lc:GetLinkedZone(tp)&0x1f
		if zone~=0 then
			Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP,zone)
		end
	end
end
function s.drcfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_PZONE) and c:IsReason(REASON_EFFECT)
end
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.drcfilter,1,nil,tp)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Draw(p,d,REASON_EFFECT)
end
