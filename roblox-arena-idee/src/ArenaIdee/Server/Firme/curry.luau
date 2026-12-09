-- CURRY (stella G, aura): il fiato rovente resta. In piu' accanto a te galleggia la ciotola fumante e sopra
-- arrivano tre barattoli di spezie che si rovesciano uno dopo l'altro ("UN PIZZICO!", "DUE!", "TROPPO!"):
-- a ogni pizzico la ciotola trema di piu' e bolle piu' forte. Attorno a te si accende un grande cerchio
-- (l'avviso), poi "TRABOCCA!": un'onda di curry bollente si allarga ad anello e scotta chi tocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OCHRE = Color3.fromRGB(215, 150, 40)
	local SPICE = { Color3.fromRGB(240, 200, 40), Color3.fromRGB(200, 50, 30), Color3.fromRGB(120, 80, 40) }
	local WORDS = { "UN PIZZICO!", "DUE!", "TROPPO!" }

	local function boil(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or OCHRE
		local hot = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 120, 30))
		local RMAX = 17 * math.clamp(item.size or 1, 0.8, 1.4)
		local bowl = S.prop("food_dish", "bowl", { item.colors[2] or Color3.fromRGB(240, 240, 235), c }, 1.8)
		S.remove(bowl, 3.6)
		local jars = {}
		for i = 1, 3 do
			jars[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.8, 0.8), color = SPICE[i], life = 2 })
		end
		local heat = 0
		S.loop(function(dt, t)
			if not (bowl.Parent and u.alive and u.root) then
				return false
			end
			local bp = u.root.Position + u.root.CFrame.RightVector * 2.4 + UP * (1 + math.sin(t * 3) * 0.2)
			local jig = heat * 0.12
			S.place(bowl, CFrame.new(bp + Vector3.new(math.sin(t * 40) * jig, 0, math.cos(t * 37) * jig)))
			for i = 1, 3 do
				local j = jars[i]
				if j.Parent then
					local tip = math.clamp((t - 0.15 - (i - 1) * 0.3) / 0.15, 0, 1)
					j.CFrame = CFrame.new(bp + UP * 3 + u.root.CFrame.LookVector * ((i - 2) * 1.2)) * CFrame.Angles(0, 0, math.pi / 2 + tip * 2.2)
				end
			end
			return t < 3.5
		end, 3.6)
		for i = 1, 3 do
			S.seq({ { 0.2 + (i - 1) * 0.3, function()
				if not bowl.Parent then
					return
				end
				heat = i
				local p = S.cf(bowl).Position
				S.say(p + UP * 4, WORDS[i], SPICE[i], 0.5)
				S.show("props", p + UP * 2.5, { mode = "ball", c = SPICE[i], n = 5 })
				S.show("smoke", p + UP, { c = Color3.fromRGB(230, 230, 230), n = 1 + i })
				S.remove(jars[i], 0.25)
			end } })
		end
		local center
		S.seq({
			{ 1.0, function()
				if not (u.alive and u.root) then
					return
				end
				center = S.ground(u.root.Position)
				S.warn(center, RMAX, 0.7, hot)
				S.say(u.model, "STA PER TRABOCCARE!", hot, 0.7)
				heat = 5
			end },
			{ 1.7, function()
				if not (center and u.alive) then
					return
				end
				S.show("label", center + UP * 6, { tx = "TRABOCCA!", c = hot })
				S.fx("pulse", { c = c, pos = center, r = RMAX })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 4, 4), color = c, transp = 0.3, mat = "Neon", life = 0.8 })
				local seen = {}
				local prev = 0
				S.anim(0.6, function(a)
					local r = 2 + (RMAX - 2) * S.ease.out(a)
					if ring.Parent then
						ring.Size = Vector3.new(1.2 + math.sin(a * math.pi), r * 2, r * 2)
						ring.CFrame = CFrame.new(center + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
						ring.Transparency = 0.3 + a * 0.5
					end
					local list = S.targets(u.team, center, r)
					for i = 1, #list do
						local v = list[i].u
						local d = (G.pos(v) - center) * Vector3.new(1, 0, 1)
						if not seen[v] and d.Magnitude >= prev - 3 then
							seen[v] = true
							S.hitOne(u, v, 10 * k, { knock = 22, up = 8, burn = 2, fx = item.fx, bag = bag })
							S.show("label", G.pos(v) + UP * 5, { tx = "SCOTTA!", c = hot, size = 0.7 })
						end
					end
					prev = r
				end, function()
					S.remove(ring)
				end)
				heat = 0.5
			end },
			{ 3.0, function()
				S.fade(bowl, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			boil(ps, item)
		end,
	}
end
