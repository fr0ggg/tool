-- MOSCHETTIERE (stella H, melee): gli affondi rapidissimi restano. Al primo colpo e poi ogni sei, attorno
-- al nemico spuntano da terra tre spade fluttuanti (e si accende il cerchio). Le tre lame si alzano e si
-- toccano in punta sopra la sua testa: "TUTTI PER UNO!", poi si ritirano, si mettono in orizzontale e
-- partono insieme in un triplo affondo verso il centro: "...UNO PER TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLADE = Color3.fromRGB(215, 220, 230)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local BLUE = Color3.fromRGB(50, 80, 190)

	-- fotogrammi chiave: { tempo, raggio, altezza, inclinazione (0 = in su, 90 = verso il centro) }
	local KEYS = {
		{ 0, 5, -3, 5 }, { 0.45, 5, 1, 5 }, { 0.85, 3.5, 1.5, 44 }, { 1.05, 3.5, 1.5, 44 },
		{ 1.35, 6.5, 2.5, 90 }, { 1.5, 6.5, 2.5, 90 }, { 1.62, 1.5, 2.5, 90 }, { 2.1, 1.5, 2.5, 90 },
	}
	local function key(t)
		for i = 1, #KEYS - 1 do
			local a, b = KEYS[i], KEYS[i + 1]
			if t <= b[1] then
				local x = math.clamp((t - a[1]) / math.max(0.001, b[1] - a[1]), 0, 1)
				return a[2] + (b[2] - a[2]) * x, a[3] + (b[3] - a[3]) * x, a[4] + (b[4] - a[4]) * x
			end
		end
		local z = KEYS[#KEYS]
		return z[2], z[3], z[4]
	end

	local function trio(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) or w.musk then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		w.musk = true
		G.after(2.3, function()
			w.musk = nil
		end, "moschettiere")
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local L = 5
		local P = S.ground(G.pos(e))
		local a0 = math.random() * 6.28
		local swords = {}
		for i = 1, 3 do
			local ang = a0 + i * 2.094
			swords[i] = {
				o = Vector3.new(math.cos(ang), 0, math.sin(ang)),
				blade = S.part({ size = Vector3.new(0.25, 0.12, L), color = item.colors[1] or BLADE, mat = "Metal", life = 2.4 }),
				guard = S.part({ size = Vector3.new(1.5, 0.25, 0.3), color = c, mat = "Metal", life = 2.4 }),
				grip = S.part({ size = Vector3.new(0.3, 0.3, 1.1), color = item.colors[2] or BLUE, life = 2.4 }),
			}
		end
		S.say(u.model, "IN GUARDIA!", c, 0.8)
		S.warn(P, 5, 1.55, c)
		S.loop(function(dt, t)
			if not (u.alive and swords[1].blade.Parent) then
				return false
			end
			local r, h, th = key(t)
			local rad = math.rad(th)
			for i = 1, 3 do
				local s = swords[i]
				local base = P + s.o * r + UP * h
				local dir = (UP * math.cos(rad) - s.o * math.sin(rad) + s.o * 0.02).Unit
				local mid = base + dir * (L / 2)
				local cf = CFrame.lookAt(mid, mid + dir)
				s.blade.CFrame = cf
				s.guard.CFrame = cf * CFrame.new(0, 0, L / 2)
				s.grip.CFrame = cf * CFrame.new(0, 0, L / 2 + 0.6)
			end
			return t < 2.1
		end, 2.2)
		S.seq({
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.show("sparkle", P + UP * 5, { c = c, n = 10, r = 1.5 })
				S.say(P + UP * 7.5, "TUTTI PER UNO!", c, 0.8)
			end },
			{ 1.62, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "...UNO PER TUTTI!", c = c, size = 1.2 })
				S.show("ring", P + UP * 2.5, { c = c, r = 4, dur = 0.4 })
				S.hit(u, P, 4, 9 * k, { knock = 30, up = 10, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 1.95, function()
				for i = 1, 3 do
					S.fade(swords[i].blade, 0.3)
					S.fade(swords[i].guard, 0.3)
					S.fade(swords[i].grip, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			trio(ps, item, w)
		end,
	}
end
