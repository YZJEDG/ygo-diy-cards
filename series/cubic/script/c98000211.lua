--暗黑方界神 演化·克里姆森·诺瓦
local s,id=GetID()
s.mentioned_counter={
	[0x1038]=true,
}
function s.initial_effect(c)
	aux.AddCodeList(c,15610297)
	c:EnableReviveLimit()
	--Custom Fusion material: (Cubic Fusion + 2 Vijam) OR (3 Vijam)
	local ef=Effect.CreateEffect(c)
	ef:SetType(EFFECT_TYPE_SINGLE)
	ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	ef:SetCode(EFFECT_FUSION_MATERIAL)
	ef:SetCondition(s.fmatcon)
	ef:SetOperation(s.fmatop)
	c:RegisterEffect(ef)
	--Contact Fusion (1/turn): shuffle hand/field(incl. SZONE)/GY/face-up banished (opp countered under 98000204) to Deck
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
	--① Unaffected by opponent's activated monster effects whose original ATK < this card's original ATK
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.immval)
	c:RegisterEffect(e1)
	--② After destroying a monster by battle: +1000 ATK and extra attack this Battle Phase
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetCondition(s.atkcon)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	--③ Both players' Main Phase: send all opp countered monsters to GY, 1000 burn each, place 1 Vijam
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.burncon)
	e3:SetTarget(s.burntg)
	e3:SetOperation(s.burnop)
	c:RegisterEffect(e3)
	--④ Quick Defuse: return self to ED on resolution, SS up to 3 non-Fusion Cubic monsters
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1,id+1000)
	e4:SetTarget(s.dftg)
	e4:SetOperation(s.dfop)
	c:RegisterEffect(e4)
end
function s.vijamfilter(c,fc)
	if c:IsFusionCode(15610297) or (c:IsFaceup() and c:GetOriginalCode()==15610297) then return true end
	if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:GetCounter(0x1038)>0 and fc then
		local tp=fc:GetControler()
		return c:IsControler(1-tp) and Duel.IsPlayerAffectedByEffect(tp,98000204)
	end
	return false
end
function s.fusmatfilter(c)
	return c:IsFusionSetCard(0xe3) and c:IsFusionType(TYPE_FUSION)
end
function s.anyfilter(c,fc,notfusion)
	local check_type=notfusion and SUMMON_TYPE_SPECIAL or SUMMON_TYPE_FUSION
	return c:IsCanBeFusionMaterial(fc,check_type) and (s.vijamfilter(c,fc) or s.fusmatfilter(c))
end
function s.fcheck3(sg,tp,fc,chkfnf)
	if #sg~=3 then return false end
	local chkf=chkfnf&0xff
	local not_fusion=chkfnf&(0x100|0x200)>0
	if not not_fusion and sg:IsExists(aux.TuneMagicianCheckX,1,nil,sg,EFFECT_TUNE_MAGICIAN_F) then return false end
	if not aux.MustMaterialCheck(sg,tp,EFFECT_MUST_BE_FMATERIAL) then return false end
	if chkf~=PLAYER_NONE and Duel.GetLocationCountFromEx(tp,tp,sg,fc)<=0 then return false end
	if aux.FCheckAdditional and not aux.FCheckAdditional(tp,sg,fc) then return false end
	if aux.FGoalCheckAdditional and not aux.FGoalCheckAdditional(tp,sg,fc) then return false end
	local vc=sg:FilterCount(s.vijamfilter,nil,fc)
	if vc>=3 then return true end
	if vc==2 then
		return sg:IsExists(function(tc) return not s.vijamfilter(tc,fc) and s.fusmatfilter(tc) end,1,nil)
	end
	return false
end
function s.fmatcon(e,g,gc,chkfnf)
	if g==nil then return aux.MustMaterialCheck(nil,e:GetHandlerPlayer(),EFFECT_MUST_BE_FMATERIAL) end
	local c=e:GetHandler()
	local tp=c:GetControler()
	local notfusion=chkfnf&0x200>0
	local mg=g:Filter(s.anyfilter,c,c,notfusion)
	if gc then
		if not mg:IsContains(gc) then return false end
		Duel.SetSelectedCard(gc)
	end
	return mg:CheckSubGroup(s.fcheck3,3,3,tp,c,chkfnf)
end
function s.fmatop(e,tp,eg,ep,ev,re,r,rp,gc,chkfnf)
	local c=e:GetHandler()
	local notfusion=chkfnf&0x200>0
	local cancel=notfusion and Duel.GetCurrentChain()==0
	local mg=eg:Filter(s.anyfilter,c,c,notfusion)
	if gc then Duel.SetSelectedCard(gc) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
	local sg=mg:SelectSubGroup(tp,s.fcheck3,cancel,3,3,tp,c,chkfnf)
	if sg then
		Duel.SetFusionMaterial(sg)
	else
		Duel.SetFusionMaterial(Group.CreateGroup())
	end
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
	local vc=sg:FilterCount(s.vijamfilter,nil,fc)
	if vc>=3 then return true end
	if vc==2 then
		return sg:IsExists(function(tc) return not s.vijamfilter(tc,fc) and s.fusmatfilter(tc) end,1,nil)
	end
	return false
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
function s.immval(e,te)
	local c=e:GetHandler()
	if te:GetOwnerPlayer()==e:GetHandlerPlayer() or not te:IsActiveType(TYPE_MONSTER) or not te:IsActivated() then
		return false
	end
	local batk=te:GetOwner():GetBaseAttack()
	return batk>=0 and batk<c:GetBaseAttack()
end
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetAttacker()==e:GetHandler() and aux.bdcon(e,tp,eg,ep,ev,re,r,rp)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsRelateToBattle() and not c:IsHasEffect(EFFECT_EXTRA_ATTACK) end
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToBattle() or not c:IsFaceup() then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(1000)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetValue(1)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
	c:RegisterEffect(e2)
end
function s.burncon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.cntfilter(c)
	return c:IsFaceup() and c:GetCounter(0x1038)>0 and c:IsAbleToGrave()
end
function s.place_vijam(c,tp,tc)
	if not tc or not Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return false end
	local e1=Effect.CreateEffect(c)
	e1:SetCode(EFFECT_CHANGE_TYPE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
	e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
	tc:RegisterEffect(e1)
	tc:RegisterFlagEffect(15610297,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET,0,1)
	return true
end
function s.plfilter(c)
	return c:IsCode(15610297) and not c:IsForbidden()
end
function s.burntg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.cntfilter,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,#g,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*1000)
end
function s.burnop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.cntfilter,tp,0,LOCATION_MZONE,nil)
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
		local ct=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
		if ct>0 then
			Duel.Damage(1-tp,ct*1000,REASON_EFFECT)
		end
	end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.plfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local pc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.plfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil):GetFirst()
		s.place_vijam(e:GetHandler(),tp,pc)
	end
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
