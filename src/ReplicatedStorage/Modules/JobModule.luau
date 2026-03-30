--[[
    JOB MODULE (V1.0)
    Configuration for all game jobs.
    Location: src/ReplicatedStorage/Modules/JobModule.luau
]]

local JobModule = {}

JobModule.Jobs = {
    ["unemployed"] = {
        Id = "unemployed",
        Name = "Cidadão",
        Description = "Nenhum trabalho ativo.",
        Salary = 0,
        Tag = "civil"
    },
    ["garbage"] = {
        Id = "garbage",
        Name = "Lixeiro",
        Description = "Colete sacos de lixo e leve-os ao depósito.",
        Salary = 100, -- Optional base salary per minute
        PayPerTask = 50, -- Per bag delivered
        Tag = "garbage",
        Requirement = nil -- Level or items?
    }
}

function JobModule.Get(id)
    return JobModule.Jobs[id] or JobModule.Jobs["unemployed"]
end

return JobModule
