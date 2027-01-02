-- ASSE DA STIRO (stella H, cavalcatura): surfi sull'asse come sempre, ma ogni tanto inchiodi e sotto
-- spuntano le gambe a X: "CRIC-CRAC!". Il telo a righe si stacca dall'asse, vola sopra il nemico e si
-- apre come un lenzuolo (cerchio d'avviso). Poi gli cade addosso e lo piega come il bucato: "PIEGA!"
-- a meta', "RIPIEGA!" in quattro, e il nemico resta stropicciato e lento: "STIRATO E PIEGATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(170, 175, 185)

	local function fold(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local c2 = item.colors[2] or Color3.fromRGB(120, 190, 240)
		local fxc = G.fxColor(item.fx, c2)
		me.dash = nil
		S.hold(me, 2.6)
		local home = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(home, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		-- le gambe a X che si aprono sotto l'asse
		local legs = {}
		for i = 1, 2 do
			legs[i] = S.part({ size = Vector3.new(0.3, 0.3, 4), color = METAL, mat = "Metal", life = 2.6 })
		end
		S.anim(0.3, function(a)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local mid = home + UP * 1.2
				if legs[i].Parent then
					legs[i].CFrame = CFrame.lookAt(mid, mid + d) * CFrame.Angles(s * 0.7 * a, 0, 0)
				end
			end
		end)
		S.say(model, "CRIC-CRAC!", c1, 0.6)
		-- il telo a righe: sale dall'asse e vola sopra il nemico
		local H = 6
		local cloth = S.part({ size = Vector3.new(2.2, 0.15, 6), color = c2, mat = "Fabric", life = 3.2, cf = S.face(home + UP * 2.6, d) })
		local stripe = S.part({ size = Vector3.new(0.6, 0.18, 6), color = c1, mat = "Fabric", life = 3.2 })
		local st = { w = 2.2, l = 6, y = H, spin = 0 }
		S.loop(function(dt, tt)
			if not (cloth.Parent and stripe.Parent) then
				return false
			end
			cloth.Size = Vector3.new(st.w, 0.15, st.l)
			stripe.Size = Vector3.new(math.max(0.2, st.w * 0.25), 0.18, st.l)
			stripe.CFrame = cloth.CFrame
			return S.alive(rec)
		end, 3.2)
		S.fly(cloth, cloth.Position, P + UP * H, 0.5, 4, function()
			if not cloth.Parent then
				return
			end
			S.anim(0.3, function(a)
				st.w = 2.2 + 5.8 * a
				st.l = 6 + 2 * a
				if cloth.Parent then
					cloth.CFrame = S.face(P + UP * (H + math.sin(a * 12) * 0.3), d)
				end
			end)
		end)
		S.warn(P, 4, 0.95, fxc)
		S.show("bubble", P + UP * 9, { tx = "BUCATO IN ARRIVO!", c = c2 })
		local seen = {}
		G.after(0.95, function()
			if not (me.alive and S.alive(rec) and cloth.Parent) then
				return
			end
			cloth.CFrame = S.face(P + UP * 1.2, d)
			S.show("label", P + UP * 6, { tx = "PIEGA!", c = c1, size = 1.1 })
			S.fx("poof", { pos = P + UP, r = 3, c = c1 })
			local _, list = S.hit(me, P, 4, 6 * k, { knock = 5, stun = 0.7, fx = item.fx, bag = rec })
			for i = 1, #(list or {}) do
				seen[list[i].u] = true
			end
			S.anim(0.2, function(a)
				st.w = 8 - 4 * a
			end)
			S.warn(P, 3, 0.6, fxc)
		end, "asse piega")
		G.after(1.6, function()
			if not (me.alive and S.alive(rec) and cloth.Parent) then
				return
			end
			S.anim(0.2, function(a)
				st.l = 8 - 4 * a
			end)
			S.show("label", P + UP * 6, { tx = "RIPIEGA!", c = c2, size = 1.2 })
			S.show("props", P + UP * 2, { mode = "wedge", c = c1, c2 = c2, n = 8, size = 0.5 })
			local _, list = S.hit(me, P, 3, 8 * k, { knock = 25, up = 12, fx = item.fx, bag = rec })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "slow", 1.5)
			end
			S.say(P + UP * 4, "STIRATO E PIEGATO!", fxc, 0.9)
			S.fade(cloth, 0.6)
			S.fade(stripe, 0.6)
		end, "asse ripiega")
		G.after(2.2, function()
			for i = 1, 2 do
				S.fade(legs[i], 0.3)
			end
		end, "asse gambe")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.2, next = G.now() + 0.3, fn = function(me, t)
				return fold(me, t, rec)
			end }
		end,
	}
end
