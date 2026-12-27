--光灵征龙-辉耀
local s,id=GetID()
function s.initial_effect(c)
	aux.EnablePendulumAttribute(c)
	--P1: your Lingzhenglong monsters cannot be targeted by opponent's card effects
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x9801))
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	--P2: quick negate opponent's field monster effect by SS or destroying self, then optionally place another Lingzhenglong in PZONE
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.pnegcon)
	e2:SetTarget(s.pnegtg)
	e2:SetOperation(s.pnegop)
	c:RegisterEffect(e2)
	--M1: turn-0 handtrap negate opponent's field monster effect (face-up to Extra cost), lock until end of next turn
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_HAND)
	e3:SetCountLimit(1,id+1000)
	e3:SetCondition(s.htcon)
	e3:SetCost(s.htcost)
	e3:SetTarget(s.httg)
	e3:SetOperation(s.htop)
	c:RegisterEffect(e3)
	--M2: banish 1 Lingzhenglong from PZONE/GY/face-up Extra to SS from hand/GY/face-up Extra
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_HAND+LOCATION_GRAVE+LOCATION_EXTRA)
	e4:SetCountLimit(1,id+2000)
	e4:SetCost(s.spcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
	--M3: quick negate activation of opponent's monster effect & banish face-down
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,3))
	e5:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_CHAINING)
	e5:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,id+3000)
	e5:SetCondition(s.mnegcon)
	e5:SetCost(s.mnegcost)
	e5:SetTarget(s.mnegtg)
	e5:SetOperation(s.mnegop)
	c:RegisterEffect(e5)
	--M4: banished -> place face-up or search 1 Lingzhenglong Spell from Deck
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,4))
	e6:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_REMOVE)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCountLimit(1,id+4000)
	e6:SetTarget(s.spthtg)
	e6:SetOperation(s.spthop)
	c:RegisterEffect(e6)
end
function s.fieldfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801)
end
function s.pnegcon(e,tp,eg,ep,ev,re,r,rp)
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and (loc&LOCATION_MZONE)~=0
		and Duel.IsChainDisablable(ev)
end
function s.pnegtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local can_sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local can_des=c:IsDestructable(e)
	if chk==0 then return can_sp or can_des end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if can_sp then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	end
	if can_des then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,c,1,0,0)
	end
end
function s.penplacefilter(c,exc)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden() and c~=exc
end
function s.pnegop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local can_sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local can_des=c:IsDestructable(e)
	local moved=false
	if can_sp and can_des then
		local op=Duel.SelectOption(tp,aux.Stringid(id,5),aux.Stringid(id,6))
		if op==0 then
			moved=Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0
		else
			moved=Duel.Destroy(c,REASON_EFFECT)>0
		end
	elseif can_sp then
		moved=Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0
	elseif can_des then
		moved=Duel.Destroy(c,REASON_EFFECT)>0
	end
	if moved and Duel.NegateEffect(ev)
		and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		and Duel.IsExistingMatchingCard(s.penplacefilter,tp,LOCATION_MZONE,0,1,nil,c)
		and Duel.SelectYesNo(tp,aux.Stringid(id,7)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local tc=Duel.SelectMatchingCard(tp,s.penplacefilter,tp,LOCATION_MZONE,0,1,1,nil,c):GetFirst()
		if tc then
			Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
		end
	end
end
function s.htcon(e,tp,eg,ep,ev,re,r,rp)
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and (loc&LOCATION_MZONE)~=0
		and Duel.IsChainDisablable(ev)
end
function s.htcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsType(TYPE_PENDULUM) and not c:IsForbidden() end
	Duel.SendtoExtraP(c,tp,REASON_COST)
end
function s.httg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end
function s.htop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END,2)
	Duel.RegisterEffect(e1,tp)
	if Duel.NegateEffect(ev)
		and Duel.IsExistingMatchingCard(s.fieldfilter,tp,LOCATION_ONFIELD,0,1,nil) then
		local rc=re:GetHandler()
		if rc:IsRelateToEffect(re) and rc:IsAbleToRemove() and Duel.SelectYesNo(tp,aux.Stringid(id,8)) then
			Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
		end
	end
end
function s.splimit(e,c)
	return not (c:IsRace(RACE_DRAGON) or c:IsType(TYPE_PENDULUM))
end
function s.has_sp_zone(c,tp)
	if c:IsLocation(LOCATION_EXTRA) then
		return c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
	end
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
function s.spcostfilter(c,tp,exc)
	if c==exc or not c:IsSetCard(0x9801) or not c:IsAbleToRemoveAsCost() then return false end
	if c:IsLocation(LOCATION_EXTRA) and not c:IsFaceup() then return false end
	if exc:IsLocation(LOCATION_EXTRA) then
		return exc:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,c,exc)>0
	end
	return Duel.GetMZoneCount(tp,c)>0
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(s.spcostfilter,tp,LOCATION_PZONE+LOCATION_GRAVE+LOCATION_EXTRA,0,1,c,tp,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.spcostfilter,tp,LOCATION_PZONE+LOCATION_GRAVE+LOCATION_EXTRA,0,1,1,c,tp,c)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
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
function s.mnegcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and rp==1-tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end
function s.mnegcostfilter(c)
	return c:IsSetCard(0x9801) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToRemoveAsCost()
end
function s.mnegcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.mnegcostfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.mnegcostfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_EXTRA,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.mnegtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc:IsRelateToEffect(re) and rc:IsAbleToRemove(tp,POS_FACEDOWN) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end
function s.mnegop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if Duel.NegateActivation(ev) and rc:IsRelateToEffect(re) then
		Duel.Remove(rc,POS_FACEDOWN,REASON_EFFECT)
	end
end
function s.spplaceable(c,tp)
	if c:IsType(TYPE_FIELD) then
		return not c:IsForbidden()
	elseif c:IsType(TYPE_CONTINUOUS) then
		return not c:IsForbidden() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	end
	return false
end
function s.spthfilter(c,tp)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_SPELL) and (c:IsAbleToHand() or s.spplaceable(c,tp))
end
function s.spthtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.spthfilter,tp,LOCATION_DECK,0,1,nil,tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK)
end
function s.spthop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local tc=Duel.SelectMatchingCard(tp,s.spthfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	if not tc then return end
	local can_th=tc:IsAbleToHand()
	local can_pl=s.spplaceable(tc,tp)
	if can_pl and (not can_th or Duel.SelectOption(tp,aux.Stringid(id,9),aux.Stringid(id,10))==0) then
		local loc=tc:IsType(TYPE_FIELD) and LOCATION_FZONE or LOCATION_SZONE
		Duel.MoveToField(tc,tp,tp,loc,POS_FACEUP,true)
	elseif can_th then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	end
end
