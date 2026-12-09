-- CRITICO (stella F, tiro): le stelle che trapassano restano. Al primo colpo e poi ogni quarto sopra la
-- tua testa spunta un enorme "!" e sale la barra "CRIT %"; un laser rosso punta il nemico (cerchio a terra).
-- Barra piena: il punto esclamativo parte come una freccia, trapassa tutti sulla linea ("CRITICO!", "x3")
-- e si pianta nel prato dietro di loro, dondolando, finche' non sparisce in uno sbuffo di stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 40, 40)
	local YELLOW = Color3.fromRGB(255, 220, 50)

	local function crit(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cr = item.colors[1] or RED
		local cy = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cr)
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 60), 14) or S.enemy(u, 50)
		local at = foe and S.ground(G.pos(foe)) or S.front(u, 20, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 2)
		local mark = S.prop("symbol", "exclamation", { cr, cy }, 3)
		S.remove(mark, 2.4)
		local laser = S.part({ size = Vector3.new(0.1, 0.1, 1), color = c, neon = true, transp = 0.3, life = 0.65 })
		S.say(u.model, "CRIT...", cy, 0.6)
		S.show("meter", u, { tx = "CRIT %", c = cy, dur = 0.6 })
		S.warn(at, 3, 0.65, c)
		-- il "!" sopra la testa trema mentre il laser punta il bersaglio
		S.anim(0.65, function(a)
			if not (u.alive and u.root) then
				return
			end
			local head = G.pos(u) + UP * 5
			if mark.Parent then
				S.place(mark, CFrame.new(head) * CFrame.Angles(0, a * 8, math.sin(a * 50) * 0.1 * a))
			end
			if laser.Parent then
				local from = G.pos(u) + UP * 1.2
				local to = at + UP * 2
				laser.Size = Vector3.new(0.1, 0.1, (to - from).Magnitude)
				laser.CFrame = CFrame.lookAt((from + to) / 2, to)
			end
		end)
		S.seq({ { 0.65, function()
			if not (u.alive and u.root and mark.Parent) then
				return
			end
			-- parte come una freccia e trapassa tutta la linea
			local from = G.pos(u) + UP * 0.5
			local d = at - from
			d = Vector3.new(d.X, 0, d.Z)
			d = d.Magnitude > 0.1 and d.Unit or S.dir(u, ps.aim)
			local to = Vector3.new(at.X, from.Y, at.Z) + d * 9
			local seen = {}
			local prev = from
			S.show("label", G.pos(u) + UP * 5, { tx = "100%", c = cy, size = 0.8 })
			S.anim(0.18, function(a)
				local p = from:Lerp(to, a)
				if mark.Parent then
					S.place(mark, CFrame.lookAt(p, p + d) * CFrame.Angles(-math.pi / 2, 0, 0))
				end
				local hit = S.sweep(u, prev, p, 2, 12 * k, { knock = 30, stun = 0.6, fx = item.fx, bag = w }, seen)
				for i = 1, #hit do
					local v = hit[i]
					S.show("label", v, { tx = "CRITICO!", c = cr, size = 1.3 })
					S.show("glyphs", v, { tx = "x3", c = cy, n = 3, mode = "rise", dur = 0.8 })
					S.flash(G.pos(v), cy, 4)
				end
				prev = p
			end, function()
				-- si pianta nel prato e dondola
				local plant = S.ground(to)
				S.fx("thud", { pos = plant, r = 2 })
				S.anim(0.7, function(a)
					if mark.Parent then
						S.place(mark, S.face(plant + UP * 0.8, d) * CFrame.Angles(0.5 + math.sin(a * 20) * 0.35 * (1 - a), 0, 0))
					end
				end, function()
					S.show("sparkle", plant + UP, { c = cy, n = 8 })
					if mark.Parent then
						S.fade(mark, 0.3)
					end
				end)
			end)
		end } })
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return crit(ps, item, w)
		end,
	}
end
