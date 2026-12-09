-- COMPUTER FISSO (stella C, arma): i virus normali restano. Ogni 8 colpi il computer va in crash:
-- un computer vero piomba davanti a te con la barra "AGGIORNAMENTO" e il cerchio blu a terra. Lo
-- schermo diventa tutto blu, "SISTEMA IN TILT": un'onda blu congela chi e' nel cerchio. Poi parte il
-- riavvio, 3... 2... 1... (cerchio rosso), il computer trema, sbuffa fumo e salta in aria in una
-- pioggia di tasti: "RIAVVIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(30, 90, 230)
	local RED = Color3.fromRGB(255, 70, 50)

	local function crash(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		print("DBGCF start", G.now())
		local green = item.colors[2] or Color3.fromRGB(80, 255, 120)
		local r = 11 * math.clamp(item.size or 1, 0.8, 1.5)
		item.ready = math.max(item.ready or 0, G.now() + 3.6)
		local dir = S.dir(u, ps.aim)
		local at = S.ground(G.pos(u) + dir * 9)
		local pc = S.prop("screen", "computer", { item.colors[1] or Color3.fromRGB(150, 150, 155), green }, 3.5)
		S.remove(pc, 4)
		local face = -dir
		S.fly(pc, at + UP * 14, at, 0.35, 0, function()
			S.fx("thud", { pos = at, r = 3 })
		end)
		S.say(u.model, "CRASH IN ARRIVO!", BLUE, 0.8)
		S.show("meter", pc, { tx = "AGGIORNAMENTO", c = green, dur = 0.8 })
		S.warn(at, r, 0.9, BLUE)

		-- le parti "schermo" del modello diventano blu
		local function blueScreen()
			for _, d in ipairs(pc:GetDescendants()) do
				if d:IsA("BasePart") and string.find(string.lower(d.Name), "screen") then
					d.Color = BLUE
					d.Material = Enum.Material.Neon
				end
			end
		end

		S.seq({
			{ 0.4, function()
				if pc.Parent then
					S.place(pc, S.face(at, face))
				end
			end },
			{ 0.9, function()
				if not (u.alive and pc.Parent) then
					return
				end
				blueScreen()
				S.show("screen", pc, { tx = "SISTEMA_IN_TILT_ERRORE", c = Color3.new(1, 1, 1), dur = 2.2 })
				S.show("ring", at, { c = BLUE, r = r, n = 2 })
				S.fx("pulse", { pos = at, r = r, c = BLUE })
				local list = G.targets(u.team, at, r)
				for i = 1, math.min(#list, 5) do
					local o = list[i].u
					S.show("label", G.pos(o) + UP * 4, { tx = "TILT!", c = BLUE })
					S.hitOne(u, o, 4 * k, { knock = 0, freeze = 1.3, bag = w })
				end
			end },
			-- riavvio: conto alla rovescia e cerchio rosso
			{ 1.3, function()
				if not (u.alive and pc.Parent) then
					return
				end
				S.show("count", pc, { n = 3, tx = "RIAVVIO!", c = RED, c2 = Color3.new(1, 1, 1), dur = 1.6 })
				S.warn(at, r * 0.8, 1.6, RED)
				local base = S.cf(pc)
				S.anim(1.6, function(a)
					if pc.Parent then
						local j = a * a * 0.35
						S.place(pc, base + Vector3.new((math.random() - 0.5) * j, 0, (math.random() - 0.5) * j))
					end
				end)
				G.after(0.8, function()
					if pc.Parent then
						S.show("smoke", pc, { c = Color3.fromRGB(90, 90, 100), n = 6 })
					end
				end, "pc fumo")
			end },
			{ 2.9, function()
				print("DBGCF", pc.Parent, u.alive, G.now())
				if not pc.Parent then
					return
				end
				S.remove(pc)
				if not u.alive then
					return
				end
				S.boom(u, at + UP, r * 0.8, 11 * k, { knock = 70, fx = item.fx, bag = w, c = G.fxColor(item.fx, green) })
				S.show("props", at + UP * 2, { mode = "cube", c = Color3.fromRGB(235, 235, 240), c2 = green, n = 16, size = 0.4 })
				S.show("label", at + UP * 5, { tx = "RIAVVIATO!", c = green })
				S.shake(at, 1.2)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 8 ~= 0 then
				return false
			end
			return crash(ps, item, w)
		end,
	}
end
