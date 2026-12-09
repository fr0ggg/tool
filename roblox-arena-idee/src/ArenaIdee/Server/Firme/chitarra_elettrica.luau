-- CHITARRA ELETTRICA (stella C, arma): i colpi normali restano. Al primo colpo e poi ogni quarto
-- "ASSOLO!": alle tue spalle spunta un amplificatore che pulsa, e dalla chitarra partono tre note
-- musicali luminose che volano sopra i nemici (cerchio a terra) e diventano fulmini: TWANG! ZZANG!
-- WAAAH! Gran finale: sbatti la chitarra a terra e parte un'onda elettrica tutto intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local SPARK = Color3.fromRGB(150, 220, 255)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WORDS = { "TWANG!", "ZZANG!", "WAAAH!" }

	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	-- nota musicale: testa tonda + gambo + bandierina
	local function note(c)
		local n = {}
		n.head = S.part({ size = Vector3.new(0.9, 0.7, 0.7), shape = "Ball", color = c, neon = true, life = 2.5 })
		n.stem = S.part({ size = Vector3.new(0.15, 1.6, 0.15), color = c, neon = true, life = 2.5 })
		n.flag = S.part({ size = Vector3.new(0.6, 0.15, 0.15), color = c, neon = true, life = 2.5 })
		return n
	end
	local function placeNote(n, p, wob)
		local cf = CFrame.new(p) * CFrame.Angles(0, 0, wob)
		if n.head.Parent then
			n.head.CFrame = cf
		end
		if n.stem.Parent then
			n.stem.CFrame = cf * CFrame.new(0.38, 0.8, 0)
		end
		if n.flag.Parent then
			n.flag.CFrame = cf * CFrame.new(0.65, 1.5, 0) * CFrame.Angles(0, 0, math.rad(-30))
		end
	end
	local function dropNote(n)
		S.remove(n.head)
		S.remove(n.stem)
		S.remove(n.flag)
	end

	local function solo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or RED
		local zap = G.fxColor(item.fx, SPARK)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		S.say(u.model, "ASSOLO!", c, 0.9)
		S.fx("swing", { model = u.model, c = zap, arc = 90, reach = 3, n = 1 })

		-- amplificatore alle spalle che pulsa a ritmo
		local amp = S.prop("appliance", "speaker", { BLACK, Color3.fromRGB(80, 80, 90), c }, 3)
		local ampPos = S.ground(G.pos(u) - dir * 3.5 + side * 1.5)
		S.place(amp, S.face(ampPos, dir))
		S.grow(amp, 0.1, 1, 0.25)
		S.remove(amp, 3)
		for i = 0, 3 do
			G.after(i * 0.5, function()
				if amp.Parent then
					S.show("ring", ampPos + UP * 1.5, { c = zap, r = 4 })
				end
			end, "amplificatore")
		end

		-- bersagli: fino a 3 nemici vicini, altrimenti punti davanti alla mira
		local spots = {}
		local list = G.targets(u.team, G.pos(u), 30)
		for i = 1, math.min(3, #list) do
			spots[i] = list[i].u
		end
		local aimP = S.aim(u, ps.aim, 26)
		for i = #spots + 1, 3 do
			spots[i] = S.ground(aimP + side * ((i - 2) * 5))
		end

		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.45, function()
				if not (u.alive and u.root) then
					return
				end
				local s = spots[i]
				local tp
				if type(s) == "table" then
					if not s.alive then
						s = S.ground(aimP + side * ((i - 2) * 5))
						tp = s
					else
						tp = S.ground(G.pos(s))
					end
				else
					tp = s
				end
				S.warn(tp, 3, 0.85, zap)
				local n = note(c)
				local from = handPos(u, dir)
				local over = tp + UP * 7
				S.anim(0.85, function(a)
					local p
					if a < 0.6 then
						local b = a / 0.6
						p = from:Lerp(over, S.ease.out(b)) + UP * math.sin(b * math.pi) * 3
					else
						p = over + UP * math.sin(a * 40) * 0.2
					end
					placeNote(n, p, math.sin(a * 12) * 0.4)
				end, function()
					dropNote(n)
					if not u.alive then
						return
					end
					S.fx("bolt", { from = over, to = tp, c = zap })
					S.show("label", over, { tx = WORDS[i], c = zap, size = 0.7 })
					S.hit(u, tp, 3, 6 * k, { knock = 15, fx = item.fx, bag = w })
				end)
			end, "nota")
		end

		-- gran finale: chitarra sbattuta a terra
		S.seq({
			{ 1.35, function()
				if u.alive and u.root then
					S.say(u.model, "GRAN FINALE!", c, 0.7)
					S.warn(S.ground(G.pos(u)), 7, 0.7, zap)
				end
			end },
			{ 2.05, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				S.fx("swing", { model = u.model, c = zap, arc = 200, reach = 5, n = 1, spin = true })
				S.fx("quake", { pos = p, r = 9 })
				S.show("ring", p + UP * 0.5, { c = zap, r = 8 })
				S.show("bolt", p, { c = zap })
				S.show("label", p + UP * 6, { tx = "CRASH!", c = c })
				S.hit(u, p, 7, 8 * k, { knock = 50, up = 25, fx = item.fx, bag = w })
				if amp.Parent then
					S.fade(amp, 0.4)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return solo(ps, item, w)
		end,
	}
end
