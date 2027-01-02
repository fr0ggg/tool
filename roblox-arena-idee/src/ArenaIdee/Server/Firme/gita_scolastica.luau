-- GITA SCOLASTICA (stella G, evocazione): i ragazzi corrono ovunque come sempre, ma ogni tanto parte il
-- fischio: "IN FILA PER DUE!". Si prendono per mano in una catena che parte dal capofila, a terra si
-- accende il cerchio dove girera', e la catena ruota come la lancetta di un orologio travolgendo chi c'e'.
-- Alla fine fanno l'appello, uno alla volta: "UNO!", "DUE!", "TRE!"... "CI SIAMO TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHISTLE = Color3.fromRGB(255, 210, 60)
	local HAND = Color3.fromRGB(240, 200, 160)
	local NUM = { "UNO!", "DUE!", "TRE!", "QUATTRO!", "CINQUE!", "SEI!" }

	local function chain(me, t, rec)
		if (rec.filaAt or 0) > G.now() or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.filaAt = G.now() + 8
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WHISTLE)
		local kids = { me }
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive and not o.busy and o.model and o.model.Parent and #kids < 5 then
				kids[#kids + 1] = o
			end
		end
		local n = #kids
		local GAP = 3
		local L = GAP * n
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- perno di lato al nemico: il nemico sta a meta' della catena
		local Pv = S.ground(P - side * (L * 0.55))
		local th = math.atan2(P.Z - Pv.Z, P.X - Pv.X)
		local th0, th1 = th - math.rad(110), th + math.rad(70)
		local st = { th = th0 }
		local function slot(i)
			return S.ground(Pv + Vector3.new(math.cos(st.th), 0, math.sin(st.th)) * (GAP * (i - 1) + 1))
		end
		local hands = {}
		for i = 1, n - 1 do
			hands[i] = S.part({ size = Vector3.new(0.3, 0.3, GAP), color = HAND, life = 2.4 })
		end
		local function ropes()
			for i = 1, n - 1 do
				local a, b = kids[i].pos + UP * 2, kids[i + 1].pos + UP * 2
				if hands[i].Parent and (b - a).Magnitude > 0.1 then
					hands[i].Size = Vector3.new(0.3, 0.3, (b - a).Magnitude)
					hands[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
		end
		S.show("label", Pv + UP * 7, { tx = "IN FILA PER DUE!", c = c, size = 0.9 })
		S.say(me.model, "FIIII!", WHISTLE, 0.6)
		S.warn(Pv, L + 1, 1.1, c)
		-- si mettono in fila tenendosi per mano
		for i = 1, n do
			local o = kids[i]
			o.busy = true
			S.hold(o, 3)
			local from = o.pos
			S.anim(0.6, function(a)
				if o.alive then
					o.pos = from:Lerp(slot(i), S.ease.out(a))
					o.facing = side
				end
				if i == n then
					ropes()
				end
			end)
		end
		-- la catena gira come una lancetta
		local seen = {}
		local last = {}
		G.after(1.1, function()
			if not S.alive(rec) then
				return
			end
			S.show("label", P + UP * 6, { tx = "GIRA LA FILA!", c = c, size = 0.9 })
			for i = 1, n do
				last[i] = slot(i)
			end
			S.anim(0.8, function(a)
				st.th = th0 + (th1 - th0) * S.ease.inOut(a)
				for i = 1, n do
					local o = kids[i]
					if o.alive then
						local p = slot(i)
						o.pos = p
						o.facing = G.flatDir(last[i], p)
						S.sweep(o, last[i] + UP * 2, p + UP * 2, 2, 7 * k, { knock = 40, up = 8, fx = item.fx, bag = rec }, seen)
						last[i] = p
					end
				end
				ropes()
			end)
		end, "gita")
		-- l'appello
		for i = 1, n do
			G.after(2.1 + i * 0.25, function()
				local o = kids[i]
				if o.alive and o.model and o.model.Parent then
					S.say(o.model, (i == n) and "CI SIAMO TUTTI!" or NUM[i], c, 0.7)
				end
			end, "gita")
		end
		G.after(2.4, function()
			for i = 1, #hands do
				S.fade(hands[i], 0.3)
			end
		end, "gita")
		G.after(3.1, function()
			for i = 1, n do
				kids[i].busy = nil
			end
		end, "gita")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 0.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return chain(me, t, rec)
				end,
			}
		end,
	}
end
