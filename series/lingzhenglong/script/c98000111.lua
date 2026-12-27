--风灵征龙-岚流
local s,id=GetID()
function s.initial_effect(c)
	aux.EnablePendulumAttribute(c)
	--P1a: Main Phase SS self from PZONE, then search 1 other-named Lingzhenglong monster
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.psptg)
	e1:SetOperation(s.pspop)
	c:RegisterEffect(e1)
	--P1b: when opponent chains to your Lingzhenglong monster effect, bounce self to rewrite opponent effect to "opponent draws 1"
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.chcon)
	e2:SetCost(s.chcost)
	e2:SetOperation(s.chop)
	c:RegisterEffect(e2)
	--M1a: when a card is placed in your PZONE, SS self from hand/GY/face-up Extra
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_MOVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_HAND+LOCATION_GRAVE+LOCATION_EXTRA)
	e3:SetCountLimit(1,id+1000)
	e3:SetCondition(s.spcon_pz)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	--M1b: when your card on field returns to hand/Extra, SS self from hand/GY/face-up Extra
	local e4=e3:Clone()
	e4:SetCode(EVENT_TO_HAND)
	e4:SetCondition(s.spcon_ret)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EVENT_TO_DECK)
	e5:SetCondition(s.spcon_ex)
	c:RegisterEffect(e5)
	--M2: quick flip up to 2 opponent face-up monsters face-down Defense, then optionally bounce 1 opponent S/T
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,3))
	e6:SetCategory(CATEGORY_POSITION+CATEGORY_TOHAND)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e6:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCountLimit(1,id+2000)
	e6:SetTarget(s.postg)
	e6:SetOperation(s.posop)
	c:RegisterEffect(e6)
	--M3: banished -> bounce 1 PZONE card (or recover 1 banished Lingzhenglong monster), then place 1 Lingzhenglong P from Deck
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,4))
	e7:SetCategory(CATEGORY_TOHAND)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e7:SetCode(EVENT_REMOVE)
	e7:SetProperty(EFFECT_FLAG_DELAY)
	e7:SetCountLimit(1,id+3000)
	e7:SetTarget(s.rectg)
	e7:SetOperation(s.recop)
	c:RegisterEffect(e7)
end
function s.thfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_MONSTER) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.psptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.pspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	if rp~=1-tp or ev<2 then return false end
	local prev_re,prev_p=Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
	if not prev_re or prev_p~=tp then return false end
	local prev_rc=prev_re:GetHandler()
	return prev_re:IsActiveType(TYPE_MONSTER) and prev_rc and prev_rc:IsSetCard(0x9801)
end
function s.chcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHandAsCost() end
	Duel.SendtoHand(c,nil,REASON_COST)
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	Duel.ChangeTargetCard(ev,g)
	Duel.ChangeChainOperation(ev,s.repop)
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- Executed under opponent's perspective: 1-tp is owner of this card
	Duel.Draw(1-tp,1,REASON_EFFECT)
end
function s.pzmovefilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_PZONE) and not c:IsPreviousLocation(LOCATION_PZONE)
end
function s.spcon_pz(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup()) and eg:IsExists(s.pzmovefilter,1,nil,tp)
end
function s.retfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsLocation(LOCATION_HAND)
end
function s.spcon_ret(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup()) and eg:IsExists(s.retfilter,1,nil,tp)
end
function s.exfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsLocation(LOCATION_EXTRA)
end
function s.spcon_ex(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup()) and eg:IsExists(s.exfilter,1,nil,tp)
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
function s.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.posfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.posfilter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectTarget(tp,s.posfilter,tp,0,LOCATION_MZONE,1,2,nil)
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,#g,0,0)
end
function s.stthfilter(c)
	return c:IsAbleToHand()
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #g>0 and Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0
		and Duel.IsExistingMatchingCard(s.stthfilter,tp,0,LOCATION_SZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
		local sg=Duel.SelectMatchingCard(tp,s.stthfilter,tp,0,LOCATION_SZONE,1,1,nil)
		if #sg>0 then
			Duel.HintSelection(sg)
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
		end
	end
end
function s.pzretfilter(c)
	return c:IsAbleToHand()
end
function s.remrecfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.plfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.pzretfilter,tp,LOCATION_PZONE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.remrecfilter,tp,LOCATION_REMOVED,0,1,nil)
	if chk==0 then return (b1 or b2) and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_PZONE+LOCATION_REMOVED)
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.IsExistingMatchingCard(s.pzretfilter,tp,LOCATION_PZONE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.remrecfilter,tp,LOCATION_REMOVED,0,1,nil)
	local ok=false
	if b1 and b2 then
		local op=Duel.SelectOption(tp,aux.Stringid(id,6),aux.Stringid(id,7))
		if op==0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
			local g=Duel.SelectMatchingCard(tp,s.pzretfilter,tp,LOCATION_PZONE,0,1,1,nil)
			ok=#g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0
		else
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,s.remrecfilter,tp,LOCATION_REMOVED,0,1,1,nil)
			ok=#g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0
		end
	elseif b1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
		local g=Duel.SelectMatchingCard(tp,s.pzretfilter,tp,LOCATION_PZONE,0,1,1,nil)
		ok=#g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0
	elseif b2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.remrecfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		ok=#g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0
	end
	if ok and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local tc=Duel.SelectMatchingCard(tp,s.plfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
		if tc then
			Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
		end
	end
end
