-- IMPOSTORE (stella D, potere): lo scatto alle spalle del nemico resta. Appena arrivato ti infili un
-- costume da "amico" con i colori del nemico (un mantello e una maschera sorridente): sopra i nemici
-- vicini spunta "UN AMICO?" e si girano a guardarti confusi. Intanto alle loro spalle si allarga una
-- pozza di colla viola (l'avviso). Dopo un attimo strappi il costume, i brandelli volano via,
-- "SORPRESA!", e la spinta li butta dentro la colla, dove restano incollati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLUE = Color3.fromRGB(170, 90, 230)
	local MASK = Color3.fromRGB(250, 245, 230)

	local function colorOf(t, fallback)
		local m = t and t.model
		if m then
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("BasePart") and d.Transparency < 0.5 and d.Name ~= "HumanoidRootPart" then
					return d.Color
				end
			end
		end
		return fallback
	end

	local function disguise(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local e = S.enemy(u, 30)
		local look = colorOf(e, item.colors[1] or Color3.fromRGB(200, 60, 60))
		local r = 6 * math.clamp(item.size or 1, 0.8, 1.4)
		-- il costume: mantello + maschera sorridente che ti seguono
		local cloak = S.part({ size = Vector3.new(3.4, 4.6, 2.4), color = look, mat = "Fabric", transp = 0.15, life = 1.6 })
		local mask = S.part({ size = Vector3.new(1.6, 1.6, 0.3), color = MASK, life = 1.6 })
		S.anim(1.1, function()
			if u.alive and u.root and cloak.Parent then
				cloak.CFrame = u.root.CFrame * CFrame.new(0, -0.3, 0)
				mask.CFrame = u.root.CFrame * CFrame.new(0, 1.8, -1.25)
			end
		end)
		local list = G.targets(u.team, G.pos(u), 26)
		for i = 1, math.min(#list, 4) do
			local o = list[i].u
			S.say(G.pos(o) + UP * 3, "UN AMICO?", look, 0.9)
			S.status(o, "confuse", 1, 1, u)
		end
		-- la pozza di colla alle spalle dei nemici (dalla tua parte opposta)
		local tp = e and S.ground(G.pos(e)) or S.front(u, 8, ps.aim)
		local away = G.flatDir(G.pos(u), tp)
		local pool = S.ground(tp + away * 4)
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), cf = CFrame.new(pool + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = GLUE, transp = 0.2, mat = "Glass", life = 3.4 })
		S.anim(0.6, function(a)
			if puddle.Parent then
				puddle.Size = Vector3.new(0.15, 9 * a + 1, 9 * a + 1)
			end
		end)
		S.warn(pool, 5, 1.6, GLUE)
		S.warn(S.ground(G.pos(u)), r, 1.1, look)
		S.seq({
			-- strappo del costume
			{ 1.1, function()
				if not (u.alive and u.root) then
					return
				end
				local at = G.pos(u)
				S.say(u.model, "SORPRESA!", GLUE, 0.9)
				for i = 1, 3 do
					local rag = S.part({ size = Vector3.new(1.2, 1.4, 0.2), color = look, mat = "Fabric", life = 1 })
					local a = i / 3 * math.pi * 2
					S.fly(rag, at + UP * 2, S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 6), 0.6, 4, function()
						S.remove(rag)
					end, 2)
				end
				S.fly(mask, mask.Position, mask.Position + UP * 6, 0.5, 0, function()
					S.remove(mask)
				end, 3)
				S.remove(cloak)
				S.fx("poof", { pos = at, r = 3, c = look })
				S.hit(u, at, r, 6 * k, { knock = 70, fx = item.fx, bag = bag })
			end },
			-- la colla
			{ 1.7, function()
				if not u.alive then
					return
				end
				local n = S.hit(u, pool, 5, 4 * k, { knock = 0, bag = bag })
				if n > 0 then
					S.show("label", pool + UP * 4, { tx = "SPLOTCH!", c = GLUE })
					local stuck = S.targets(u.team, pool, 5)
					for i = 1, #stuck do
						S.status(stuck[i].u, "glue", 1.5, 1, u)
					end
				end
				S.fade(puddle, 1.2)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				disguise(ps, item)
			end, "impostore")
		end,
	}
end
