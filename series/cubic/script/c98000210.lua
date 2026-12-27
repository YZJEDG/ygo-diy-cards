--方界帝 演化·因陀罗
local s,id=GetID()
s.mentioned_counter={
	[0x1038]=true,
}
function s.initial_effect(c)
	aux.AddCodeList(c,15610297)
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep(c,s.vijamfilter,2,false)
	--Contact Fusion (1/turn): shuffle 2 Vijam (hand/field incl. SZONE/GY/face-up banished; opp countered under 98000204) to Deck
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,3))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCountLimit(1,id+3000+EFFECT_COUNT_CODE_OATH)
	e0:SetCondition(s.cfcon)
	e0:SetTarget(s.cftg)
	e0:SetOperation(s.cfop)
	e0:SetValue(SUMMON_TYPE_FUSION)
	c:RegisterEffect(e0)
	--① Quick negate & destroy + 800 burn by returning 1 Vijam to Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_DAMAGE+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	--② Quick Defuse: return self to ED on resolution, SS up to 2 non-Fusion Cubic monsters, optional Counter
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER+CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+1000)
	e2:SetTarget(s.dftg)
	e2:SetOperation(s.dfop)
	c:RegisterEffect(e2)
end
function s.cntcond(e)
	return e:GetHandler():GetCounter(0x1038)>0
end
function s.vijamfilter(c,fc)
	if c:IsFusionCode(15610297) or (c:IsFaceup() and c:GetOriginalCode()==15610297) then return true end
	if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:GetCounter(0x1038)>0 and fc then
		local tp=fc:GetControler()
		return c:IsControler(1-tp) and Duel.IsPlayerAffectedByEffect(tp,98000204)
	end
	return false
end
function s.cfmatfilter(c,fc)
	if not c:IsAbleToDeckOrExtraAsCost() then return false end
	if c:IsLocation(LOCATION_MZONE+LOCATION_SZONE+LOCATION_REMOVED) and not c:IsFaceup() then return false end
	return c:IsCode(15610297) or c:GetOriginalCode()==15610297
end
function s.oppcfmatfilter(c)
	return c:IsFaceup() and c:GetCounter(0x1038)>0 and c:IsAbleToDeckOrExtraAsCost()
end
function s.get_cf_mats(tp,fc)
	local mg=Duel.GetMatchingGroup(s.cfmatfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_SZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,nil,fc)
	if Duel.IsPlayerAffectedByEffect(tp,98000204) then
		local og=Duel.GetMatchingGroup(s.oppcfmatfilter,tp,0,LOCATION_MZONE,nil)
		mg:Merge(og)
	end
	return mg
end
function s.cfcheck(sg,tp,fc)
	return #sg==2 and Duel.GetLocationCountFromEx(tp,tp,sg,fc)>0
end
function s.cfcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local mg=s.get_cf_mats(tp,c)
	return mg:CheckSubGroup(s.cfcheck,2,2,tp,c)
end
function s.cftg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local mg=s.get_cf_mats(tp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=mg:SelectSubGroup(tp,s.cfcheck,true,2,2,tp,c)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.cfop(e,tp,eg,ep,ev,re,r,rp,c)
	local sg=e:GetLabelObject()
	local hg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
	local fg=sg-hg
	if #hg>0 then
		Duel.ConfirmCards(1-tp,hg)
	end
	if #fg>0 then
		Duel.HintSelection(fg)
	end
	c:SetMaterial(sg)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST+REASON_MATERIAL)
	sg:DeleteGroup()
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Duel.IsChainNegatable(ev)
		and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.retfilter(c)
	return c:GetOriginalCode()==15610297 and c:IsAbleToDeck()
		and (not c:IsLocation(LOCATION_ONFIELD+LOCATION_REMOVED) or c:IsFaceup())
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.retfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,800)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.retfilter),tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #g==0 then return end
	Duel.HintSelection(g)
	if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and Duel.NegateActivation(ev) then
		if re:GetHandler():IsRelateToEffect(re) then
			Duel.Destroy(eg,REASON_EFFECT)
		end
		Duel.Damage(1-tp,800,REASON_EFFECT)
	end
end
function s.dfspfilter(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_FUSION)
		and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.oppfilter(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x1038,1)
end
function s.dftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToExtra() and Duel.GetMZoneCount(tp,c)>0
		and Duel.IsExistingMatchingCard(s.dfspfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.dfop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and c:IsLocation(LOCATION_EXTRA) then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<=0 then return end
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		ft=math.min(ft,2)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.dfspfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,ft,nil,e,tp)
		if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
			and Duel.IsExistingMatchingCard(s.oppfilter,tp,0,LOCATION_MZONE,1,nil)
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)
			local oc=Duel.SelectMatchingCard(tp,s.oppfilter,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
			if oc then
				oc:AddCounter(0x1038,1)
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_CANNOT_ATTACK)
				e1:SetCondition(s.cntcond)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				oc:RegisterEffect(e1)
				local e2=e1:Clone()
				e2:SetCode(EFFECT_DISABLE)
				oc:RegisterEffect(e2)
			end
		end
	end
end
