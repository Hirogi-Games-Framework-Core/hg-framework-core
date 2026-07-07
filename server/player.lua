-- Player object factory. Each online player gets one of these; it owns the
-- in-memory state and knows how to sync itself to its client and save itself
-- to the database (via hgpostgresql).

local VALID_ACCOUNTS = { cash = true, bank = true }

function CreatePlayer(source, identifier, row)
    local self = {}

    self.source = source
    self.identifier = identifier
    self.name = GetPlayerName(source)
    self.money = { cash = row.money, bank = row.bank }
    self.position = row.position

    local jobName = Jobs[row.job] and row.job or 'unemployed'
    local jobDef = Jobs[jobName]
    local grade = jobDef.grades[row.job_grade] and row.job_grade or 0
    self.job = {
        name = jobName,
        label = jobDef.label,
        grade = grade,
        gradeLabel = jobDef.grades[grade].label,
        salary = jobDef.grades[grade].salary,
    }

    function self.GetData()
        return {
            identifier = self.identifier,
            name = self.name,
            money = self.money,
            job = self.job,
            position = self.position,
        }
    end

    function self.Sync()
        TriggerClientEvent('hg-framework:client:setPlayerData', self.source, self.GetData())
    end

    function self.Notify(message)
        TriggerClientEvent('hg-framework:client:notify', self.source, message)
    end

    function self.GetMoney(account)
        return self.money[account]
    end

    function self.AddMoney(account, amount)
        amount = math.floor(tonumber(amount) or 0)
        if not VALID_ACCOUNTS[account] or amount <= 0 then
            return false
        end
        self.money[account] = self.money[account] + amount
        TriggerClientEvent('hg-framework:client:moneyUpdated', self.source, self.money)
        return true
    end

    function self.RemoveMoney(account, amount)
        amount = math.floor(tonumber(amount) or 0)
        if not VALID_ACCOUNTS[account] or amount <= 0 or self.money[account] < amount then
            return false
        end
        self.money[account] = self.money[account] - amount
        TriggerClientEvent('hg-framework:client:moneyUpdated', self.source, self.money)
        return true
    end

    function self.SetJob(name, grade)
        local jobDefinition = Jobs[name]
        if not jobDefinition then
            return false
        end
        grade = tonumber(grade) or 0
        local gradeDef = jobDefinition.grades[grade]
        if not gradeDef then
            return false
        end

        self.job = {
            name = name,
            label = jobDefinition.label,
            grade = grade,
            gradeLabel = gradeDef.label,
            salary = gradeDef.salary,
        }
        TriggerClientEvent('hg-framework:client:jobUpdated', self.source, self.job)
        return true
    end

    function self.Save()
        PostgreSQL.update(
            [[UPDATE players
              SET name = $2, money = $3, bank = $4, job = $5, job_grade = $6, position = $7, last_seen = now()
              WHERE identifier = $1]],
            {
                self.identifier,
                self.name,
                self.money.cash,
                self.money.bank,
                self.job.name,
                self.job.grade,
                json.encode(self.position),
            }
        )
    end

    return self
end
