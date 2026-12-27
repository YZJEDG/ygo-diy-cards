--方界胎 毗贾姆之核
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,15610297)
	--Fusion Summon: 1 Vijam or Level 4 or lower Cubic monster
	c:EnableReviveLimit()
	aux.AddFusionProcMix(c,false,false,s.matfilter)
	--Contact Fusion (1/turn): send 1 material on own field (incl. SZONE) to GY as Fusion Summon
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,6))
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
	--① On Fusion Summon: search 1 Cubic Spell/Trap; Cubic ED lock this turn
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--② Both turns Quick: tribute self, SS or place up to 2 Vijam from hand/Deck/GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+1000)
	e2:SetCost(s.vjcost)
	e2:SetTarget(s.vjtg)
	e2:SetOperation(s.vjop)
	c:RegisterEffect(e2)
end
function s.is_lv4_below_cubic(c)
	if not (c:IsSetCard(0xe3) and c:GetOriginalType()&TYPE_MONSTER~=0) then return false end
	if c:GetOriginalType()&(TYPE_XYZ+TYPE_LINK)~=0 then return false end
	if c:IsLocation(LOCATION_SZONE) then
		return c:GetOriginalLevel()>0 and c:GetOriginalLevel()<=4
	end
	return c:GetLevel()>0 and c:IsLevelBelow(4)
end
function s.matfilter(c,fc)
	if c:IsFusionCode(15610297) or (c:IsFaceup() and c:GetOriginalCode()==15610297) then return true end
	if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:GetCounter(0x1038)>0 and fc then
		local tp=fc:GetControler()
		if c:IsControler(1-tp) and Duel.IsPlayerAffectedByEffect(tp,98000204) then return true end
	end
	return c:IsFusionSetCard(0xe3) and c:GetOriginalType()&TYPE_MONSTER~=0
		and c:GetOriginalType()&(TYPE_XYZ+TYPE_LINK)==0
		and (c:GetOriginalLevel()>0 and c:GetOriginalLevel()<=4)
end
function s.cfmatfilter(c,fc)
	if not c:IsFaceup() or not c:IsAbleToGraveAsCost() then return false end
	if c:IsLocation(LOCATION_SZONE) then
		return c:IsCode(15610297) or c:GetOriginalCode()==15610297 or s.is_lv4_below_cubic(c)
	end
	return c:IsCode(15610297) or c:GetOriginalCode()==15610297 or s.is_lv4_below_cubic(c)
end
function s.cfcheck(sg,tp,fc)
	return #sg==1 and Duel.GetLocationCountFromEx(tp,tp,sg,fc)>0
end
function s.cfcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local mg=Duel.GetMatchingGroup(s.cfmatfilter,tp,LOCATION_MZONE+LOCATION_SZONE,0,nil,c)
	return mg:CheckSubGroup(s.cfcheck,1,1,tp,c)
end
function s.cftg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local mg=Duel.GetMatchingGroup(s.cfmatfilter,tp,LOCATION_MZONE+LOCATION_SZONE,0,nil,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=mg:SelectSubGroup(tp,s.cfcheck,true,1,1,tp,c)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.cfop(e,tp,eg,ep,ev,re,r,rp,c)
	local sg=e:GetLabelObject()
	Duel.HintSelection(sg)
	c:SetMaterial(sg)
	Duel.SendtoGrave(sg,REASON_COST+REASON_MATERIAL)
	sg:DeleteGroup()
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.thfilter(c)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetDescription(aux.Stringid(id,5))
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(0xe3)
end
function s.vjcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.vjfilter(c,e,tp,ft_m,ft_s)
	if not c:IsCode(15610297) then return false end
	local can_sp=ft_m>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local can_pl=ft_s>0 and not c:IsForbidden()
	return can_sp or can_pl
end
function s.vjtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ft_m=Duel.GetMZoneCount(tp,e:GetHandler())
		local ft_s=Duel.GetLocationCount(tp,LOCATION_SZONE)
		return (ft_m>0 or ft_s>0)
			and Duel.IsExistingMatchingCard(s.vjfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,ft_m,ft_s)
	end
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
function s.vjop(e,tp,eg,ep,ev,re,r,rp)
	for i=1,2 do
		local ft_m=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local ft_s=Duel.GetLocationCount(tp,LOCATION_SZONE)
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.vjfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp,ft_m,ft_s)
		if #g==0 then break end
		if i==2 and not Duel.SelectYesNo(tp,aux.Stringid(id,4)) then break end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
		local tc=g:Select(tp,1,1,nil):GetFirst()
		if not tc then break end
		local can_sp=ft_m>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
		local can_pl=ft_s>0 and not tc:IsForbidden()
		local op=0
		if can_sp and can_pl then
			op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
		elseif can_sp then
			op=0
		else
			op=1
		end
		if op==0 then
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		else
			s.place_vijam(e:GetHandler(),tp,tc)
		end
	end
end
