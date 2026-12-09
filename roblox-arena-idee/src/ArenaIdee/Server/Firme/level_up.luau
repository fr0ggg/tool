-- LEVEL UP (stella E, potere): resta il potenziamento normale. In piu' sotto i tuoi piedi compare una
-- barra dell'esperienza a sei tacche che si accendono una dopo l'altra con scritte sempre piu' acute
-- ("tin... tiin... TIIIN!"), mentre attorno si allarga il cerchio dorato (l'avviso). A "LIVELLO SU!"
-- dal punto in cui eri esplode una colonna di luce che spinge via chi era nel cerchio, e per 8 s
-- diventi piu' grosso, con un'aura dorata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local BLUE = Color3.fromRGB(90, 200, 255)
	local OFF = Color3.fromRGB(50, 50, 70)
	local TXT = { "tin", "tiin", "tiiin", "TIIN", "TIIIN", "TIIIIN!" }

	-- piu' grosso per un po' (solo i personaggi dei giocatori si possono scalare)
	local function bigger(u, time)
		local char = u.model
		if not (u.player and char) then
			return
		end
		local base = char:GetAttribute("BaseScale") or 1
		pcall(function()
			char:ScaleTo(base * 1.25)
		end)
		G.after(time, function()
			if char.Parent then
				pcall(function()
					char:ScaleTo(base)
				end)
			end
		end, "level up")
	end

	local function levelUp(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GOLD)
		local base = S.ground(G.pos(u))
		local R = 15 * math.clamp(item.size or 1, 0.8, 1.4)
		S.warn(base, R, 1.2, c)
		-- la barra: sei tacche che seguono i piedi
		local bar = {}
		for i = 1, 6 do
			bar[i] = S.part({ size = Vector3.new(1, 0.25, 0.7), color = OFF, life = 1.5 })
		end
		S.anim(1.2, function(a)
			if not (u.alive and u.root) then
				return
			end
			local cf = u.root.CFrame
			local side = cf.RightVector
			local p = S.ground(G.pos(u)) + UP * 0.15 - Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z) * 1.4
			for i = 1, 6 do
				if bar[i].Parent then
					bar[i].CFrame = CFrame.lookAt(p + side * ((i - 3.5) * 1.1), p + side * ((i - 3.5) * 1.1) + side)
				end
			end
		end)
		for i = 1, 6 do
			S.seq({ { i * 0.18, function()
				local b = bar[i]
				if b and b.Parent and u.alive then
					b.Material = Enum.Material.Neon
					b.Color = i == 6 and c or BLUE
					S.show("label", b.Position + UP * (1.5 + i * 0.4), { tx = TXT[i], c = i == 6 and c or BLUE, size = 0.35 + i * 0.08 })
				end
			end } })
		end
		S.seq({ { 1.2, function()
			for i = 1, 6 do
				S.remove(bar[i])
			end
			if not u.alive then
				return
			end
			S.title(u, "LIVELLO SU!", c)
			S.say(u.model, "LIVELLO SU!", c, 1.2)
			-- la colonna di luce e l'onda che spinge via
			local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), cf = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.2, life = 1.2 })
			S.anim(0.5, function(a)
				if col.Parent then
					col.Size = Vector3.new(30 * a + 1, 3 + a * 2, 3 + a * 2)
					col.CFrame = CFrame.new(base + UP * (15 * a)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end, function()
				S.fade(col, 0.6)
			end)
			S.show("spot", base, { c = c, r = 4, dur = 1 })
			S.flash(base, c, R)
			S.show("confetti", base + UP * 6, { c = c, c2 = BLUE, n = 20 })
			S.hit(u, base, R, 8 * k, { knock = 80, up = 30, fx = item.fx, bag = bag })
			bigger(u, 8)
			S.fx("aura", { c = c, model = u.model, r = 4, time = 8 })
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			levelUp(ps, item)
		end,
	}
end
