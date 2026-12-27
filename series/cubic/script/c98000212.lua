--终焉方界超神 毗贾姆·三位一体
local s,id=GetID()
s.mentioned_counter={
	[0x1038]=true,
}
function s.initial_effect(c)
	aux.AddCodeList(c,15610297)
	c:EnableReviveLimit()
	aux.AddFusionProcMix(c,false,false,s.fusmatfilter,s.vijamfilter,s.vijamfilter)
	--Must be Fusion Summoned
	local e0_lim=Effect.CreateEffect(c)
	e0_lim:SetType(EFFECT_TYPE_SINGLE)
	e0_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0_lim:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0_lim:SetValue(aux.fuslimit)
	c:RegisterEffect(e0_lim)
	--Contact Fusion (1/turn): shuffle 1 Cubic Fusion + 2 Vijam (hand/field incl. SZONE/GY/face-up banished; opp countered under 98000204) to Deck
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,4))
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
	--① On Fusion Summon: place 1 Cubic Counter on all face-up opp monsters
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_COUNTER+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.cntcon)
	e1:SetTarget(s.cnttg)
	e1:SetOperation(s.cntop)
	c:RegisterEffect(e1)
	--② Cannot be targeted or destroyed by opponent's card effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetValue(aux.indoval)
	c:RegisterEffect(e3)
	--③ Both turns Quick: target 1 own Vijam (field/GY/face-up banished) + 1 opp card -> return & banish
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_TODECK+CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1,id+1000)
	e4:SetTarget(s.rmtg)
	e4:SetOperation(s.rmop)
	c:RegisterEffect(e4)
	--④ On attack declaration: halve opponent's LP
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,2))
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetOperation(s.hvop)
	c:RegisterEffect(e5)
	--⑤ Quick Defuse: return self to ED on resolution, SS up to 3 non-Fusion Cubic monsters
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,3))
	e6:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetRange(LOCATION_MZONE)
	e6:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e6:SetCountLimit(1,id+2000)
	e6:SetTarget(s.dftg)
	e6:SetOperation(s.dfop)
	c:RegisterEffect(e6)
end
function s.cntcond(e)
	return e:GetHandler():GetCounter(0x1038)>0
end
function s.fusmatfilter(c)
	return c:IsFusionSetCard(0xe3) and c:IsFusionType(TYPE_FUSION)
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
	if c:IsLocation(LOCATION_SZONE) then
		return c:GetOriginalCode()==15610297
			or (c:IsSetCard(0xe3) and (c:GetOriginalType()&(TYPE_MONSTER+TYPE_FUSION))==(TYPE_MONSTER+TYPE_FUSION))
	end
	return c:GetOriginalType()&TYPE_MONSTER~=0 and (s.vijamfilter(c,fc) or s.fusmatfilter(c))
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
	if #sg~=3 or Duel.GetLocationCountFromEx(tp,tp,sg,fc)<=0 then return false end
	return sg:IsExists(function(tc)
		if not (tc:IsControler(tp) and s.fusmatfilter(tc)) then return false end
		local rest=sg:Clone()
		rest:RemoveCard(tc)
		return rest:FilterCount(s.vijamfilter,nil,fc)==2
	end,1,nil)
end
function s.cfcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local mg=s.get_cf_mats(tp,c)
	return mg:CheckSubGroup(s.cfcheck,3,3,tp,c)
end
function s.cftg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local mg=s.get_cf_mats(tp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=mg:SelectSubGroup(tp,s.cfcheck,true,3,3,tp,c)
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
function s.cntcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.oppfilter(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x1038,1)
end
function s.cnttg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.oppfilter,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,g,#g,0x1038,1)
end
function s.cntop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.oppfilter,tp,0,LOCATION_MZONE,nil)
	for tc in aux.Next(g) do
		tc:AddCounter(0x1038,1)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetCondition(s.cntcond)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE)
		tc:RegisterEffect(e2)
	end
end
function s.retfilter(c)
	return c:GetOriginalCode()==15610297 and c:IsAbleToDeck()
		and (not c:IsLocation(LOCATION_ONFIELD+LOCATION_REMOVED) or c:IsFaceup())
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then
		return Duel.IsExistingTarget(s.retfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
			and Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g1=Duel.SelectTarget(tp,s.retfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g2=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g1,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g2,1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	local g1=g:Filter(Card.IsControler,nil,tp)
	local g2=g:Filter(Card.IsControler,nil,1-tp)
	local tc1=g1:GetFirst()
	local tc2=g2:GetFirst()
	if tc1 and Duel.SendtoDeck(tc1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and tc2 then
		Duel.Remove(tc2,POS_FACEUP,REASON_EFFECT)
	end
end
function s.hvop(e,tp,eg,ep,ev,re,r,rp)
	Duel.SetLP(1-tp,math.ceil(Duel.GetLP(1-tp)/2))
end
function s.dfspfilter(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_FUSION)
		and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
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
		ft=math.min(ft,3)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.dfspfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,ft,nil,e,tp)
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
