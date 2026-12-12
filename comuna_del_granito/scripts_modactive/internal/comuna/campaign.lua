--@ module=true

function newCampaign()
    return {
        regime='colony', petition='none', winter_year=-1,
        local_editions=0, royal_editions=0, last_vote_season=-1,
        yes=0, no=0,
    }
end

function openWinter(s, year, season)
    if season ~= 3 or s.regime ~= 'colony' or year <= s.winter_year
            or s.petition == 'pending' or s.petition == 'royal_due' then
        return false
    end
    s.winter_year, s.petition = year, 'pending'
    return true
end

function decide(s, decision)
    if s.regime ~= 'colony' or s.petition ~= 'pending' then return false end
    if decision ~= 'royal_due' and decision ~= 'local' then return false end
    s.petition = decision
    return true
end

function inquiryStatus(s)
    if s.inquiry then return s.inquiry.status end
    if s.local_editions > 0 then return 'open' end
    return 'unavailable'
end

function appointInvestigator(s, id, name, day)
    if inquiryStatus(s) ~= 'open' then return false end
    s.inquiry = {status='investigating', agent_id=id, agent_name=name, due_day=day+3}
    return true
end

function requestWitnesses(s)
    if inquiryStatus(s) ~= 'open' then return false end
    s.inquiry = {status='appeal'}
    return true
end

function advanceInvestigation(s, day, present)
    if inquiryStatus(s) ~= 'investigating' then return end
    if not present then
        s.inquiry = nil
        return 'El agente ya no está disponible. La asamblea puede reasignar el expediente.'
    end
    if day < s.inquiry.due_day then return end
    s.inquiry.status = 'sealed'
    return s.inquiry.agent_name .. ' recuperó las actas en el almacén. El informe queda bajo sello.'
end

function canNominate(s, season)
    if s.local_editions == 0 or s.secretariat then return false end
    local last = s.last_nomination
    return not last or last.season ~= season or last.won or last.won==nil and last.yes > last.no
end

-- Una candidatura se somete a ratificación por los adultos presentes.
function electSecretary(s, season, candidate, voters, appoint, supports, scrutiny)
    if not canNominate(s, season) then return end
    local yes, nominated = 0, false
    for _, voter in ipairs(voters) do
        if voter.id == candidate.id then
            yes, nominated = yes + 1, true
        elseif supports(voter) then
            yes = yes + 1
        end
    end
    if not nominated then return end
    local no = #voters - yes
    local won=yes>no
    if scrutiny then won=scrutiny.pass end
    if won and appoint and not appoint() then
        return 'El puesto o la candidatura ya no están disponibles. El congreso puede repetir la votación.'
    end
    s.last_nomination = {name=candidate.name, season=season, yes=yes, no=no, won=won, id=candidate.id}
    if won then
        local term=s.charter and (s.charter.laws.mandato and 2 or s.charter.term) or 4
        s.secretariat = {id=candidate.id, name=candidate.name, until_season=season+term, manifesto='unused'}
        return ('%s ocupa la secretaría durante %d estaciones. A favor: %d. En contra: %d.'):format(candidate.name,term,yes,no)
    end
    return ('Candidatura rechazada. A favor: %d. En contra: %d. Podéis presentar otra la estación siguiente.'):format(yes, no)
end

function reviewMandate(s, season, present)
    local office = s.secretariat
    if not office or (present and season < office.until_season) then return end
    s.secretariat = nil
    return 'Termina el mandato electo. La secretaría vuelve a ser provisional hasta el próximo congreso.'
end

function commissionManifesto(s)
    if not s.secretariat or s.secretariat.manifesto ~= 'unused' then return false end
    s.secretariat.manifesto = 'queued'
    return true
end

function printEdition(s,day)
    local c=s.charter
    if c and c.laws.prensa then
        if c.bill and c.bill.hearing and day then c.bill.due=math.max(day,c.bill.due-2) end
        if inquiryStatus(s)=='open' or inquiryStatus(s)=='investigating' then s.inquiry={status='appeal'} end
    end
    if s.petition == 'royal_due' then
        s.royal_editions = s.royal_editions + 1
        s.petition = 'royal'
        return 'La imprenta ha publicado el edicto real. La siguiente tirada vuelve al comité.', 'real_impreso'
    end
    if inquiryStatus(s) == 'appeal' then
        s.inquiry.status = 'public'
        return 'Sale la circular. Un testigo entrega las actas, guardadas por error en el almacén.', 'publico'
    end
    if s.secretariat and s.secretariat.manifesto == 'queued' then
        s.secretariat.manifesto = 'printed'
        return 'Sale el manifiesto de autogobierno firmado por ' .. s.secretariat.name .. '.', 'manifiesto'
    end
    s.local_editions = s.local_editions + 1
    if s.local_editions == 1 then
        return 'Sale el primer número de La Voz del Granito. Faltan las actas originales. Abre «comuna».', 'prensa'
    end
    return 'Sale el número ' .. s.local_editions .. ' de La Voz del Granito.', 'prensa'
end

function votingBlock(s, season_id, voters)
    if s.regime == 'commune' then return 'La asamblea ya proclamó la comuna.' end
    if s.petition ~= 'royal' and s.petition ~= 'local' then
        return 'Primero hay que resolver el edicto de invierno.'
    end
    if s.local_editions == 0 then return 'Hace falta un número de La Voz del Granito.' end
    if voters == 0 then return 'Hace falta al menos un ciudadano adulto presente.' end
    if s.last_vote_season == season_id then return 'La siguiente votación será la próxima estación.' end
end

function vote(s, season_id, yes, no)
    local block = votingBlock(s, season_id, yes + no)
    if block then return false, block end
    s.last_vote_season, s.yes, s.no = season_id, yes, no
    if yes > no then
        s.regime = 'commune'
        return true, 'La asamblea proclama la Comuna del Granito. Terminan los edictos de la corona.'
    end
    return true, 'La colonia sigue en el reino. Podéis volver a votar la próxima estación.'
end
