--万象灵征龙-创世极
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion material: 2 to 6 different-Attribute Lingzhenglong monsters
	aux.AddFusionProcFunRep2(c,s.ffilter,2,6,false)
	aux.EnablePendulumAttribute(c,false)
	--Summon condition: only Fusion Summon or own contact fusion effect
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	--Track distinct attributes used for Fusion Summon
	local em=Effect.CreateEffect(c)
	em:SetType(EFFECT_TYPE_SINGLE)
	em:SetCode(EFFECT_MATERIAL_CHECK)
	em:SetValue(s.valcheck)
	c:RegisterEffect(em)
	--Contact Fusion (either Main Phase, 1/turn)
	local ec=Effect.CreateEffect(c)
	ec:SetDescription(aux.Stringid(id,0))
	ec:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	ec:SetType(EFFECT_TYPE_QUICK_O)
	ec:SetCode(EVENT_FREE_CHAIN)
	ec:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	ec:SetRange(LOCATION_EXTRA)
	ec:SetCountLimit(1,id+4000)
	ec:SetCondition(s.cfcon)
	ec:SetTarget(s.cftg)
	ec:SetOperation(s.cfop)
	c:RegisterEffect(ec)
	--P1: your Pendulum Summon cannot be negated
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_DISABLE_SPSUMMON)
	e1:SetProperty(EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTarget(s.pdisptg)
	c:RegisterEffect(e1)
	--P2: Main Phase SS up to 2 different-Attribute Lingzhenglong ignoring summoning conditions (negated), return self to Extra face-up
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.psptg)
	e2:SetOperation(s.pspop)
	c:RegisterEffect(e2)
	--M1: on SS, apply 2 / 4 / 6 Attribute tier effects
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+1000)
	e3:SetTarget(s.efftg)
	e3:SetOperation(s.effop)
	c:RegisterEffect(e3)
	--M2: leaves field from MZONE because of opponent -> place in PZONE (pop 1 own PZONE if full)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(s.lfcon)
	e4:SetTarget(s.lftg)
	e4:SetOperation(s.lfop)
	c:RegisterEffect(e4)
end
function s.ffilter(c,fc,sumtype,tp,sub,mg,sg)
	return c:IsFusionSetCard(0x9801) and c:IsFusionType(TYPE_MONSTER)
		and (not sg or not sg:IsExists(Card.IsFusionAttribute,1,c,c:GetFusionAttribute()))
end
function s.splimit(e,se,sp,st)
	local c=e:GetHandler()
	if (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION then return true end
	return se and se:GetHandler()==c and c:IsLocation(LOCATION_EXTRA)
end
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g and #g>0 then
		local ct=g:GetClassCount(Card.GetAttribute)
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD,0,1,ct)
	end
end
function s.cfcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ph=Duel.GetCurrentPhase()
	return c:IsFacedown() and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2)
end
function s.cffilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeckAsCost()
end
function s.cfgcheck(g,tp,fc)
	return g:GetClassCount(Card.GetAttribute)==#g and Duel.GetLocationCountFromEx(tp,tp,g,fc)>0
end
function s.cftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.cffilter,tp,LOCATION_ONFIELD+LOCATION_EXTRA+LOCATION_REMOVED,0,nil)
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,true,false)
		and g:CheckSubGroup(s.cfgcheck,2,6,tp,c) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_ONFIELD+LOCATION_EXTRA+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.cfop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_EXTRA) then return end
	local g=Duel.GetMatchingGroup(s.cffilter,tp,LOCATION_ONFIELD+LOCATION_EXTRA+LOCATION_REMOVED,0,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:SelectSubGroup(tp,s.cfgcheck,false,2,6,tp,c)
	if sg and #sg>=2 then
		local ct=sg:GetClassCount(Card.GetAttribute)
		if Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_COST)>0 then
			c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD,0,1,ct)
			Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
		end
	end
end
function s.pdisptg(e,c)
	return c:IsSummonPlayer(e:GetHandlerPlayer()) and c:IsSummonType(SUMMON_TYPE_PENDULUM)
end
function s.pspfilter(c,e,tp)
	return c:IsSetCard(0x9801) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_DECK) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.pspgcheck(g,tp)
	if g:GetClassCount(Card.GetAttribute)~=#g then return false end
	local ex_g=g:Filter(Card.IsLocation,nil,LOCATION_EXTRA)
	local ex_ct=#ex_g
	local m_ct=#g-ex_ct
	local ex_ok=true
	if ex_ct>0 then
		ex_ok=Duel.GetLocationCountFromEx(tp,tp,nil,ex_g:GetFirst())>=ex_ct
	end
	return ex_ok and Duel.GetLocationCount(tp,LOCATION_MZONE)>=m_ct
end
function s.psptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.pspfilter,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_REMOVED,0,nil,e,tp)
	if chk==0 then return g:CheckSubGroup(s.pspgcheck,1,1,tp) and c:IsAbleToExtra() end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,c,1,0,0)
end
function s.pspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local max_ct=2
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then max_ct=1 end
	local g=Duel.GetMatchingGroup(s.pspfilter,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_REMOVED,0,nil,e,tp)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:SelectSubGroup(tp,s.pspgcheck,false,1,max_ct,tp)
		if sg and #sg>0 then
			local tc=sg:GetFirst()
			while tc do
				if Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_DISABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e1)
					local e2=Effect.CreateEffect(c)
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetCode(EFFECT_DISABLE_EFFECT)
					e2:SetValue(RESET_TURN_SET)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
				end
				tc=sg:GetNext()
			end
			Duel.SpecialSummonComplete()
		end
	end
	if c:IsRelateToEffect(e) then
		Duel.SendtoExtraP(c,tp,REASON_EFFECT)
	end
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ct=c:GetFlagEffectLabel(id) or 0
	if chk==0 then return ct>=2 end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil),0,0,0)
	if ct>=4 then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE)
	end
end
function s.rmfilter(c,tp)
	return c:IsAbleToRemove(tp,POS_FACEDOWN)
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetFlagEffectLabel(id) or 0
	if ct<2 then return end
	-- 2+: negate all face-up cards opponent controls until end of turn
	local ng=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	local nc=ng:GetFirst()
	while nc do
		Duel.NegateRelatedChain(nc,RESET_TURN_SET)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		nc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		nc:RegisterEffect(e2)
		if nc:IsType(TYPE_TRAPMONSTER) then
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			nc:RegisterEffect(e3)
		end
		nc=ng:GetNext()
	end
	-- 4+: banish up to ct cards from opponent field/GY face-down
	if ct>=4 and Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil,tp)
		and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local rg=Duel.SelectMatchingCard(tp,s.rmfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,ct,nil,tp)
		if #rg>0 then
			Duel.Remove(rg,POS_FACEDOWN,REASON_EFFECT)
		end
	end
	-- 6: unaffected by opponent's activated effects + Dragons +1000 ATK + attack all opponent monsters
	if ct>=6 and c:IsRelateToEffect(e) and c:IsFaceup() then
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_IMMUNE_EFFECT)
		e4:SetValue(s.efilter)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e4)
		local e5=Effect.CreateEffect(c)
		e5:SetType(EFFECT_TYPE_FIELD)
		e5:SetCode(EFFECT_UPDATE_ATTACK)
		e5:SetTargetRange(LOCATION_MZONE,0)
		e5:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_DRAGON))
		e5:SetValue(1000)
		e5:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e5,tp)
		local e6=Effect.CreateEffect(c)
		e6:SetType(EFFECT_TYPE_FIELD)
		e6:SetCode(EFFECT_ATTACK_ALL)
		e6:SetTargetRange(LOCATION_MZONE,0)
		e6:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_DRAGON))
		e6:SetValue(1)
		e6:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e6,tp)
	end
end
function s.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActivated()
end
function s.lfcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) and rp==1-tp
end
function s.lftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if not (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_PZONE)
	end
end
function s.lfop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_PZONE,0,1,1,nil)
		if #g>0 then
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
	if c:IsRelateToEffect(e) and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
