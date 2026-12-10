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
    return not last or last.season ~= season or last.yes > last.no
end

-- Una candidatura se somete a ratificación por los adultos presentes.
function electSecretary(s, season, candidate, voters, appoint)
    if not canNominate(s, season) then return end
    local yes, nominated = 0, false
    for _, voter in ipairs(voters) do
        if voter.id == candidate.id then
            yes, nominated = yes + 1, true
        elseif math.abs(voter.cooperation - candidate.cooperation) +
                math.abs(voter.tradition - candidate.tradition) <= 35 then
            yes = yes + 1
        end
    end
    if not nominated then return end
    local no = #voters - yes
    if yes > no and appoint and not appoint() then
        return 'El puesto o la candidatura ya no están disponibles. El congreso puede repetir la votación.'
    end
    s.last_nomination = {name=candidate.name, season=season, yes=yes, no=no}
    if yes > no then
        s.secretariat = {id=candidate.id, name=candidate.name, until_season=season+4, manifesto='unused'}
        return ('%s ocupa la secretaría por un año. A favor: %d. En contra: %d.'):format(candidate.name, yes, no)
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

function printEdition(s)
    if s.petition == 'royal_due' then
        s.royal_editions = s.royal_editions + 1
        s.petition = 'royal'
        return 'La imprenta ha publicado el edicto real. La siguiente tirada vuelve al comité.'
    end
    if inquiryStatus(s) == 'appeal' then
        s.inquiry.status = 'public'
        return 'Sale la circular. Un testigo entrega las actas, guardadas por error en el almacén.'
    end
    if s.secretariat and s.secretariat.manifesto == 'queued' then
        s.secretariat.manifesto = 'printed'
        return 'Sale el manifiesto de autogobierno firmado por ' .. s.secretariat.name .. '.'
    end
    s.local_editions = s.local_editions + 1
    if s.local_editions == 1 then
        return 'Sale el primer número de La Voz del Granito. Faltan las actas originales. Abre «comuna».'
    end
    return 'Sale el número ' .. s.local_editions .. ' de La Voz del Granito.'
end

function favorsCommune(s, unit_id, cooperation, tradition)
    local convictions = math.max(-24, math.min(24, cooperation - tradition))
    local inclination = (unit_id * 7) % 23 - 11
    local press = math.min(60, s.local_editions * 6)
    local policy = 0
    if s.petition == 'local' then policy = 8 end
    if s.petition == 'royal' or s.petition == 'royal_due' then policy = -8 end
    local case_support = 0
    local outcome = inquiryStatus(s)
    if outcome == 'public' and cooperation >= tradition then case_support = 8 end
    if outcome == 'sealed' and tradition > cooperation then case_support = 8 end
    local manifesto = s.secretariat and s.secretariat.manifesto == 'printed' and 6 or 0
    return convictions + inclination + press + policy + case_support + manifesto > 0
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
