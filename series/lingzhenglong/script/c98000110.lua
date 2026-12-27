--水灵征龙-潮汐
local s,id=GetID()
function s.initial_effect(c)
	aux.EnablePendulumAttribute(c)
	--P1: Main Phase send 1 Lingzhenglong P from Deck face-up to Extra or GY, then SS self OR destroy self & place 1 Lingzhenglong P from Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOEXTRA+CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.ptg)
	e1:SetOperation(s.pop)
	c:RegisterEffect(e1)
	--M1: send 1 other-named Lingzhenglong monster from Deck face-up to Extra (cost) -> SS self from hand/GY/face-up Extra
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE+LOCATION_EXTRA)
	e2:SetCountLimit(1,id+1000)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--M2: quick place 1 opponent face-up monster or 1 monster in either GY as Continuous Spell in owner's S/T Zone
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+2000)
	e3:SetTarget(s.pltg)
	e3:SetOperation(s.plop)
	c:RegisterEffect(e3)
	--M3: used as Fusion/Synchro/Link material or banished -> draw 1, optionally return 1 opponent face-up S/T to bottom of Deck
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))
	e4:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BE_MATERIAL)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,id+3000)
	e4:SetCondition(s.matcon)
	e4:SetTarget(s.drtg)
	e4:SetOperation(s.drop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_REMOVE)
	e5:SetCondition(aux.TRUE)
	c:RegisterEffect(e5)
end
function s.deckpfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and (not c:IsForbidden() or c:IsAbleToGrave())
end
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.deckpfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,0,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,LOCATION_DECK)
end
function s.plfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
function s.pop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local tc=Duel.SelectMatchingCard(tp,s.deckpfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if not tc then return end
	local can_te=not tc:IsForbidden()
	local can_gy=tc:IsAbleToGrave()
	local sent=false
	if can_te and can_gy then
		local op=Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))
		if op==0 then
			sent=Duel.SendtoExtraP(tc,tp,REASON_EFFECT)>0
		else
			sent=Duel.SendtoGrave(tc,REASON_EFFECT)>0
		end
	elseif can_te then
		sent=Duel.SendtoExtraP(tc,tp,REASON_EFFECT)>0
	elseif can_gy then
		sent=Duel.SendtoGrave(tc,REASON_EFFECT)>0
	end
	if not sent or not c:IsRelateToEffect(e) then return end
	local can_sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local can_des=c:IsDestructable(e) and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_DECK,0,1,nil)
	if can_sp and can_des then
		local op2=Duel.SelectOption(tp,aux.Stringid(id,6),aux.Stringid(id,7),aux.Stringid(id,8))
		if op2==0 then
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		elseif op2==1 and Duel.Destroy(c,REASON_EFFECT)>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
			local pc=Duel.SelectMatchingCard(tp,s.plfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
			if pc then Duel.MoveToField(pc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
		end
	elseif can_sp and Duel.SelectYesNo(tp,aux.Stringid(id,6)) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	elseif can_des and Duel.SelectYesNo(tp,aux.Stringid(id,7)) then
		if Duel.Destroy(c,REASON_EFFECT)>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
			local pc=Duel.SelectMatchingCard(tp,s.plfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
			if pc then Duel.MoveToField(pc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
		end
	end
end
function s.spcostfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsCode(id) and not c:IsForbidden()
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.spcostfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.spcostfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoExtraP(g,tp,REASON_COST)
end
function s.has_sp_zone(c,tp)
	if c:IsLocation(LOCATION_EXTRA) then
		return c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
	end
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return s.has_sp_zone(c,tp) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and s.has_sp_zone(c,tp) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.splimit(e,c)
	return not (c:IsRace(RACE_DRAGON) or c:IsType(TYPE_PENDULUM))
end
function s.mvfilter(c)
	if not c:IsType(TYPE_MONSTER) or c:IsForbidden() then return false end
	if c:IsLocation(LOCATION_MZONE) and not c:IsFaceup() then return false end
	return Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE)>0
end
function s.pltg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_MZONE) and s.mvfilter(chkc)
		and (chkc:IsLocation(LOCATION_GRAVE) or chkc:IsControler(1-tp)) end
	if chk==0 then return Duel.IsExistingTarget(s.mvfilter,tp,LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	Duel.SelectTarget(tp,s.mvfilter,tp,LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil)
end
function s.plop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or tc:IsImmuneToEffect(e) then return end
	local owner=tc:GetOwner()
	if Duel.GetLocationCount(owner,LOCATION_SZONE)<=0 then return end
	if Duel.MoveToField(tc,tp,owner,LOCATION_SZONE,POS_FACEUP,true) then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	return (r&(REASON_FUSION+REASON_SYNCHRO+REASON_LINK))~=0
end
function s.sttdfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToDeck()
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	if Duel.Draw(p,d,REASON_EFFECT)>0
		and Duel.IsExistingMatchingCard(s.sttdfilter,tp,0,LOCATION_SZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,9)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,s.sttdfilter,tp,0,LOCATION_SZONE,1,1,nil)
		if #g>0 then
			Duel.HintSelection(g)
			Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
		end
	end
end
