-- OMINO DI PAN DI ZENZERO (stella H, evocazione): gli omini corrono e mordono come sempre. Ogni tanto uno
-- grida "BOTTONI!": tutti si fermano, alzano le braccia e si staccano dal petto i bottoni di caramella, che
-- volano ad arco sul nemico (ogni bottone ha il suo cerchietto d'avviso) e scoppiano "POP!" in zucchero
-- colorato. Poi gli omini si guardano la pancia rimasta senza bottoni: "EHI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GUMS = { Color3.fromRGB(255, 80, 120), Color3.fromRGB(90, 220, 110), Color3.fromRGB(255, 210, 60) }

	local function buttons(me, t, rec)
		if not (S.alive(rec) and t and t.alive) then
			return false
		end
		if rec.btnUntil and G.now() < rec.btnUntil then
			return false
		end
		local list = {}
		for _, b in ipairs(rec.units) do
			if b.alive and b.model and b.model.Parent and #list < 3 then
				list[#list + 1] = b
			end
		end
		if #list == 0 then
			return false
		end
		rec.btnUntil = G.now() + 6
		local item = rec.item
		local k = S.mul(item)
		local P = S.ground(G.pos(t))
		S.say(me.model, "BOTTONI!", item.colors[2] or Color3.new(1, 1, 1), 0.9)
		local n = 0
		for i = 1, #list do
			local b = list[i]
			S.hold(b, 1.6)
			S.pose(b.model, "ArmL", CFrame.Angles(math.rad(-150), 0, 0), 0.25)
			S.pose(b.model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.25)
			for j = 1, 2 do
				n = n + 1
				local ang = n * 2.1
				local r = (n == 1) and 0 or 2.6
				local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r)
				local col = GUMS[(n % 3) + 1]
				local delay = 0.15 + (j - 1) * 0.15
				S.warn(to, 2.5, 0.75 + delay, col)
				G.after(delay, function()
					if not (b.alive and S.alive(rec)) then
						return
					end
					local from = G.pos(b) + UP * (b.height or 4) * 0.55
					local g = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = col, mat = "Glass", life = 1.2, cf = CFrame.new(from) })
					S.fly(g, from, to + UP * 0.5, 0.75, 7, function()
						S.remove(g)
						if not S.alive(rec) then
							return
						end
						S.fx("pop", { c = col, pos = to, r = 2.5 })
						S.show("sparkle", to + UP, { c = col, n = 5 })
						S.hit(b.alive and b or me, to, 2.5, 3 * k, { knock = 10, fx = item.fx, bag = rec })
					end)
				end, "pan di zenzero")
			end
		end
		S.seq({
			{ 0.7, function()
				S.show("label", P + UP * 6, { tx = "POP!", c = GUMS[1], size = 1.1 })
			end },
			{ 1.3, function()
				for i = 1, #list do
					local b = list[i]
					if b.alive and b.model then
						S.pose(b.model, "ArmL", CFrame.new(), 0.2)
						S.pose(b.model, "ArmR", CFrame.new(), 0.2)
						S.pose(b.model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.2)
						S.say(b.model, "EHI!", Color3.new(1, 1, 1), 0.7)
					end
				end
			end },
			{ 1.8, function()
				for i = 1, #list do
					if list[i].model and list[i].model.Parent then
						S.pose(list[i].model, "Head", CFrame.new(), 0.2)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 1.6,
				next = G.now() + 0.8,
				fn = function(me, target)
					return buttons(me, target, rec)
				end,
			}
		end,
	}
end
