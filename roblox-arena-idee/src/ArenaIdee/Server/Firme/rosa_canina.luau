-- ROSA CANINA (stella Q, summon): il cane fatto di rose spinose corre e morde come sempre. Ogni tanto pero'
-- fa il cane: scodinzola, "WOF!", e sputa tre CINORRODI, le bacche rosse della rosa canina, che volano
-- attorno al nemico e si nascondono sottoterra come ossi: "NASCOSTI!". Poi se ne scorda: "DOV'ERANO?",
-- annusa e scava come un matto, e le bacche saltano fuori da terra una dopo l'altra, "SCAVA!", ognuna
-- col suo cerchio. L'ultima era proprio sotto il nemico: "TROVATA!", e schizza su tra le spine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HIP = Color3.fromRGB(220, 50, 40)
	local DIRT = Color3.fromRGB(120, 85, 50)
	local PINK = Color3.fromRGB(255, 150, 180)

	local function bury(me, t, rec)
		if rec.caninaBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.caninaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cH = HIP
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cH)
		local model = me.model
		S.hold(me, 3)
		local M = G.pos(me) + UP * 1.5
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local spots = {}
		for i = 1, 2 do
			local a = (i == 1) and 1.1 or -1.1
			local off = CFrame.Angles(0, a, 0):VectorToWorldSpace(-d)
			spots[i] = P + off * 3.2
		end
		spots[3] = P
		for i = 0, 3 do
			G.after(i * 0.12, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.Angles(0, (i % 2 == 0) and 0.6 or -0.6, 0), 0.1)
				end
			end, "canina coda")
		end
		S.say(model, "WOF!", cP, 0.5)
		for i = 1, 3 do
			G.after(0.1 + i * 0.12, function()
				local h = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.1, 0.8), color = cH, life = 0.8, pos = M })
				S.fly(h, M, spots[i] + UP * 0.3, 0.35, 5, function()
					S.fx("poof", { c = DIRT, pos = spots[i], r = 1 })
					S.fade(h, 0.2)
				end)
			end, "canina sputa")
		end
		G.after(0.6, function()
			S.say(P + UP * 5, "NASCOSTI!", cP, 0.5)
		end, "canina nascosti")
		local function dig(i, t0, r, dmg, txt)
			G.after(t0 - 0.6, function()
				S.warn(spots[i], r, 0.6, c)
			end, "canina avviso")
			G.after(t0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local Q = spots[i]
				local h = S.part({ shape = "Ball", size = Vector3.new(1, 1.4, 1) * (i == 3 and 1.8 or 1), color = cH, life = 1, pos = Q })
				S.fly(h, Q, Q + UP * (i == 3 and 7 or 4), 0.35, 0)
				S.fade(h, 0.9)
				S.show("props", Q, { mode = "cube", c = DIRT, n = i == 3 and 12 or 6, size = 0.4 })
				S.show("label", Q + UP * 5, { tx = txt, c = (i == 3) and cH or DIRT, size = i == 3 and 1.3 or 0.8 })
				S.hit(me, Q, r, dmg * k, { knock = (i == 3) and 12 or 4, up = (i == 3) and 26 or 8, fx = item.fx, bag = rec })
				if model.Parent then
					S.pose(model, (i % 2 == 1) and "LegFL" or "LegFR", CFrame.Angles(-0.9, 0, 0), 0.1)
				end
			end, "canina scava")
		end
		G.after(0.95, function()
			S.say(model, "DOV'ERANO?", cP, 0.6)
			S.show("glyphs", model, { tx = "?", c = cP, n = 3, mode = "rise" })
		end, "canina annusa")
		dig(1, 1.55, 2.6, 3, "SCAVA!")
		dig(2, 1.9, 2.6, 3, "SCAVA!")
		G.after(1.6, function()
			if t.alive and (G.pos(t) - P).Magnitude < 5 then
				spots[3] = S.ground(G.pos(t))
			end
		end, "canina fiuto")
		dig(3, 2.45, 3.6, 8, "TROVATA!")
		G.after(2.8, function()
			if model.Parent then
				S.pose(model, "LegFL", CFrame.new(), 0.1)
				S.pose(model, "LegFR", CFrame.new(), 0.1)
				S.pose(model, "Tail", CFrame.new(), 0.1)
			end
			rec.caninaBusy = nil
		end, "canina fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return bury(me, t, rec)
				end,
			}
		end,
	}
end
