--方界兽 演化·迦楼罗
local s,id=GetID()
s.mentioned_counter={
	[0x1038]=true,
}
function s.initial_effect(c)
	aux.AddCodeList(c,15610297)
	c:EnableReviveLimit()
	aux.AddFusionProcMix(c,false,false,s.vijamfilter,s.cubicfilter)
	--Contact Fusion (1/turn): shuffle hand/field(incl. SZONE)/GY/face-up banished materials to Deck as Fusion Summon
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
	--① On Fusion Summon: foolish 1 Cubic card, then Set 1 Cubic S/T from Deck/GY
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.tgcon)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	--② Quick Defuse: return self to ED on resolution, SS 1 non-Fusion Cubic monster, optional Counter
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
function s.cubicfilter(c,fc)
	if s.vijamfilter(c,fc) then return true end
	return c:IsFusionSetCard(0xe3) and (c:GetOriginalType()&TYPE_MONSTER~=0 or c:IsFusionType(TYPE_MONSTER))
end
function s.cfmatfilter(c,fc)
	if not c:IsAbleToDeckOrExtraAsCost() then return false end
	if c:IsLocation(LOCATION_MZONE+LOCATION_SZONE+LOCATION_REMOVED) and not c:IsFaceup() then return false end
	if c:IsLocation(LOCATION_SZONE) then
		return c:GetOriginalCode()==15610297 or (c:IsSetCard(0xe3) and c:GetOriginalType()&TYPE_MONSTER~=0)
	end
	return c:GetOriginalType()&TYPE_MONSTER~=0 and (s.vijamfilter(c,fc) or s.cubicfilter(c,fc))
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
	if #sg~=2 or Duel.GetLocationCountFromEx(tp,tp,sg,fc)<=0 then return false end
	local c1=sg:GetFirst()
	local c2=sg:GetNext()
	return (s.vijamfilter(c1,fc) and s.cubicfilter(c2,fc))
		or (s.vijamfilter(c2,fc) and s.cubicfilter(c1,fc))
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
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.tgfilter(c)
	return c:IsSetCard(0xe3) and c:IsAbleToGrave()
end
function s.setfilter(c)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		if #sg>0 then
			Duel.SSet(tp,sg)
		end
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
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.dfspfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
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
