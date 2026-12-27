--圣灵征龙-苍穹律
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsRace,RACE_DRAGON),1)
	aux.EnablePendulumAttribute(c,false)
	--Alt Synchro Summon procedure (1/turn): treat 1 original-Level 5+ Dragon on field (incl. SZONE face-up original monsters) as Tuner + 1+ Dragons with total original Level >= 10; Pendulums go face-up to Extra, others to GY
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,6))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCountLimit(1,id+100+EFFECT_COUNT_CODE_OATH)
	e0:SetValue(SUMMON_TYPE_SYNCHRO)
	e0:SetCondition(s.altsyncon)
	e0:SetTarget(s.altsyntg)
	e0:SetOperation(s.altsynop)
	c:RegisterEffect(e0)
	--P1: opponent cannot respond to activation of your Lingzhenglong monsters' effects
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_PZONE)
	e1:SetOperation(s.chainop)
	c:RegisterEffect(e1)
	--P2: Main Phase pop self, negate 1 face-up opponent card until end of turn, then SS 1 banished Lingzhenglong
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.pentg)
	e2:SetOperation(s.penop)
	c:RegisterEffect(e2)
	--M1: quick rewrite opponent's activated effect to "destroy 1 opponent's Lingzhenglong card"
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+1000)
	e3:SetCondition(s.chcon)
	e3:SetCost(s.chcost)
	e3:SetOperation(s.chop)
	c:RegisterEffect(e3)
	--M2: after opponent's activated effect resolves, place 1 banished Lingzhenglong monster in PZONE
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_CHAIN_SOLVED)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+2000)
	e4:SetCondition(s.plcon)
	e4:SetTarget(s.pltg)
	e4:SetOperation(s.plop)
	c:RegisterEffect(e4)
	--M2-replace: if destroyed in MZONE, place in PZONE instead
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_DESTROY_REPLACE)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetTarget(s.reptg)
	e5:SetOperation(s.repop2)
	c:RegisterEffect(e5)
end
function s.is_dragon_orig(c)
	return c:IsRace(RACE_DRAGON) or (c:GetOriginalRace()&RACE_DRAGON~=0)
end
function s.synmatfilter(c)
	if not c:IsFaceup() then return false end
	if (c:GetOriginalType()&TYPE_MONSTER)==0 then return false end
	if not s.is_dragon_orig(c) then return false end
	if c:GetOriginalLevel()<=0 then return false end
	if (c:GetOriginalType()&TYPE_PENDULUM)~=0 then
		return not c:IsForbidden()
	else
		return c:IsAbleToGraveAsCost()
	end
end
function s.syntunerfilter(c)
	return s.is_dragon_orig(c) and c:GetOriginalLevel()>=5
end
function s.syngoal(g,tp,sc)
	return #g>=2
		and g:IsExists(s.syntunerfilter,1,nil)
		and g:GetSum(Card.GetOriginalLevel)>=10
		and Duel.GetLocationCountFromEx(tp,tp,g,sc)>0
end
function s.altsyncon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(s.synmatfilter,tp,LOCATION_MZONE+LOCATION_SZONE,0,c)
	return #g>=2 and g:CheckSubGroup(s.syngoal,2,#g,tp,c)
end
function s.altsyntg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local cp=c:GetControler()
	local g=Duel.GetMatchingGroup(s.synmatfilter,cp,LOCATION_MZONE+LOCATION_SZONE,0,c)
	Duel.Hint(HINT_SELECTMSG,cp,HINTMSG_SMATERIAL)
	local sg=g:SelectSubGroup(cp,s.syngoal,true,2,#g,cp,c)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.is_orig_pend(c)
	return (c:GetOriginalType()&TYPE_PENDULUM)~=0
end
function s.altsynop(e,tp,eg,ep,ev,re,r,rp,c)
	local sg=e:GetLabelObject()
	if not sg then return end
	local pg=sg:Filter(s.is_orig_pend,nil)
	local ng=sg:Filter(aux.NOT(s.is_orig_pend),nil)
	c:SetMaterial(sg)
	if #pg>0 then
		Duel.SendtoExtraP(pg,nil,REASON_COST+REASON_MATERIAL+REASON_SYNCHRO)
	end
	if #ng>0 then
		Duel.SendtoGrave(ng,REASON_COST+REASON_MATERIAL+REASON_SYNCHRO)
	end
	sg:DeleteGroup()
end
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if rp==tp and re:IsActiveType(TYPE_MONSTER) and rc:IsOnField() and rc:IsSetCard(0x9801) then
		Duel.SetChainLimit(s.chainlm)
	end
end
function s.chainlm(e,rp,tp)
	return tp==rp
end
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDestructable(e) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,c,1,0,0)
end
function s.remspfilter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or Duel.Destroy(c,REASON_EFFECT)==0 then return end
	if Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
		local tc=Duel.SelectMatchingCard(tp,aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
		if tc then
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			if tc:IsType(TYPE_TRAPMONSTER) then
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				tc:RegisterEffect(e3)
			end
		end
	end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.remspfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp)
		and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.remspfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and (re:IsActiveType(TYPE_MONSTER) or re:IsActiveType(TYPE_SPELL+TYPE_TRAP))
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsAbleToRemoveAsCost()
end
function s.chcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD+LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD+LOCATION_EXTRA,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	Duel.ChangeTargetCard(ev,g)
	Duel.ChangeChainOperation(ev,s.repop)
end
function s.rdesfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801)
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- Executed under opponent's perspective: 1-tp is owner of Sovereign Law
	local g=Duel.GetMatchingGroup(s.rdesfilter,tp,0,LOCATION_ONFIELD,nil)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local sg=g:Select(tp,1,1,nil)
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
function s.plcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
function s.plfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9801) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
function s.pltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_REMOVED,0,1,nil) end
end
function s.plop(e,tp,eg,ep,ev,re,r,rp)
	if not (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=Duel.SelectMatchingCard(tp,s.plfilter,tp,LOCATION_REMOVED,0,1,1,nil):GetFirst()
	if tc then
		Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
		and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) end
	return Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,5))
end
function s.repop2(e,tp,eg,ep,ev,re,r,rp)
	Duel.MoveToField(e:GetHandler(),tp,tp,LOCATION_PZONE,POS_FACEUP,true)
end
