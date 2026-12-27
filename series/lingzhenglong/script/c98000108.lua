--暗灵征龙-晦冥
local s,id=GetID()
function s.initial_effect(c)
	aux.EnablePendulumAttribute(c)
	--P1: quick banish self from PZONE when opponent activates GY/banished effect or searches/revives -> negate or banish 1, then place 1 face-up Extra Lingzhenglong P in PZONE
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.pdiscon)
	e1:SetCost(s.pdiscost)
	e1:SetTarget(s.pdistg)
	e1:SetOperation(s.pdisop)
	c:RegisterEffect(e1)
	--M1: turn-0 handtrap (Ash-like) send self face-up to Extra, lock until end of next turn
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id+1000)
	e2:SetCondition(s.htcon)
	e2:SetCost(s.htcost)
	e2:SetTarget(s.httg)
	e2:SetOperation(s.htop)
	c:RegisterEffect(e2)
	--M2: banish 1 Lingzhenglong from PZONE/GY/face-up Extra to SS from hand/GY/face-up Extra
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_HAND+LOCATION_GRAVE+LOCATION_EXTRA)
	e3:SetCountLimit(1,id+2000)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	--M3: quick negate S/T effect, banish it, and lock opponent from activating same-name cards this turn
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))
	e4:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+3000)
	e4:SetCondition(s.stnegcon)
	e4:SetCost(s.stnegcost)
	e4:SetTarget(s.stnegtg)
	e4:SetOperation(s.stnegop)
	c:RegisterEffect(e4)
	--M4: banished -> Set 1 Lingzhenglong Trap from Deck (can activate this turn)
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,4))
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_REMOVE)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCountLimit(1,id+4000)
	e5:SetTarget(s.settg)
	e5:SetOperation(s.setop)
	c:RegisterEffect(e5)
end
function s.fieldfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801)
end
function s.is_ash_like_chain(ev,re)
	local ex_th,_,_,_,dv_th=Duel.GetOperationInfo(ev,CATEGORY_TOHAND)
	local ex_sp,_,_,_,dv_sp=Duel.GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON)
	local ex_s=re:IsHasCategory(CATEGORY_SEARCH)
	local ex_d=re:IsHasCategory(CATEGORY_DRAW)
	local th_deck=ex_th and ((dv_th&LOCATION_DECK)==LOCATION_DECK)
	local sp_deck=ex_sp and ((dv_sp&LOCATION_DECK)==LOCATION_DECK)
	local sp_gy=ex_sp and ((dv_sp&LOCATION_GRAVE)==LOCATION_GRAVE)
	return ex_s or ex_d or th_deck or sp_deck or sp_gy
end
function s.pdiscon(e,tp,eg,ep,ev,re,r,rp)
	if rp~=1-tp then return false end
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	local from_gy_rm=(loc&(LOCATION_GRAVE+LOCATION_REMOVED))~=0
	local ex_th,_,_,_,dv_th=Duel.GetOperationInfo(ev,CATEGORY_TOHAND)
	local ex_sp,_,_,_,dv_sp=Duel.GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON)
	local add_deck=re:IsHasCategory(CATEGORY_SEARCH) or (ex_th and ((dv_th&LOCATION_DECK)==LOCATION_DECK))
	local revive_gy=ex_sp and ((dv_sp&LOCATION_GRAVE)==LOCATION_GRAVE)
	return from_gy_rm or add_deck or revive_gy
end
function s.pdiscost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.pdistg(e,tp,eg,ep,ev,re,r,rp,chk)
	local can_dis=Duel.IsChainDisablable(ev)
	local can_rm=Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil)
	if chk==0 then return can_dis or can_rm end
	if can_dis then
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	end
	if can_rm then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE)
	end
end
function s.expenfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
function s.pdisop(e,tp,eg,ep,ev,re,r,rp)
	local can_dis=Duel.IsChainDisablable(ev)
	local can_rm=Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil)
	local did=false
	if can_dis and can_rm then
		local op=Duel.SelectOption(tp,aux.Stringid(id,5),aux.Stringid(id,6))
		if op==0 then
			did=Duel.NegateEffect(ev)
		else
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,nil)
			did=#g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0
		end
	elseif can_dis then
		did=Duel.NegateEffect(ev)
	elseif can_rm then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,nil)
		did=#g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0
	end
	if did and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		and Duel.IsExistingMatchingCard(s.expenfilter,tp,LOCATION_EXTRA,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,7)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local tc=Duel.SelectMatchingCard(tp,s.expenfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
		if tc then
			Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
		end
	end
end
function s.htcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and s.is_ash_like_chain(ev,re) and Duel.IsChainDisablable(ev)
end
function s.htcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsType(TYPE_PENDULUM) and not c:IsForbidden() end
	Duel.SendtoExtraP(c,tp,REASON_COST)
end
function s.httg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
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
		and Duel.IsExistingMatchingCard(s.fieldfilter,tp,LOCATION_ONFIELD,0,1,nil)
		and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,8)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil)
		if #g>0 then
			Duel.HintSelection(g)
			Duel.Destroy(g,REASON_EFFECT)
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
function s.stnegcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and rp==1-tp and re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainDisablable(ev)
end
function s.stnegcostfilter(c)
	return c:IsSetCard(0x9801) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToRemoveAsCost()
end
function s.stnegcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.stnegcostfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.stnegcostfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_EXTRA,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.stnegtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end
function s.stnegop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if Duel.NegateEffect(ev) then
		if rc:IsRelateToEffect(re) then
			Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
		end
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE)
		e1:SetTargetRange(0,1)
		e1:SetLabel(rc:GetOriginalCodeRule())
		e1:SetValue(s.aclimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.aclimit(e,re,tp)
	return re:GetHandler():IsOriginalCodeRule(e:GetLabel())
end
function s.setfilter(c)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local tc=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc and Duel.SSet(tp,tc)>0 then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
