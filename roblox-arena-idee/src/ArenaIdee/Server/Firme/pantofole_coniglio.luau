-- PANTOFOLE A CONIGLIETTO (stella Q, summon): le due pantofole pelose saltano addosso ai nemici come
-- sempre. Ogni tanto una si ferma, muove il nasino e grida "CALZA!": una pantofolina gemella vola ad arco
-- fino al cerchio rosa per terra. Se il nemico e' li', gli si infila al piede, gli spuntano due orecchie
-- da coniglio e lui deve saltellare per forza: "HOP! HOP! HOP!"... e all'ultimo salto "PLOF!", tutto intontito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local PINK = Color3.fromRGB(255, 160, 200)

	local function slipper(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		S.hold(me, 1.2)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		S.say(me.model, "CALZA!", cP, 0.7)
		S.warn(P, 3.5, 0.8, c)
		local L = 3.6
		local mini = S.model(item, { scale = 0.45 })
		S.fly(mini, A + UP * 1, P + UP * 0.6, 0.8, 7, nil, 1)
		S.remove(mini, L)
		G.after(0.8, function()
			if not (S.alive(rec) and me.alive) then
				S.remove(mini)
				return
			end
			S.show("poof", P + UP, { c = cW, n = 5 })
			local n, list = S.hit(me, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
			local v = list[1] and list[1].u
			if not v then
				S.say(P + UP * 3, "MANCATO...", cP, 0.6)
				S.fade(mini, 0.3)
				return
			end
			-- orecchie da coniglio sopra la testa del nemico
			local ears = {}
			for i = 1, 2 do
				ears[i] = S.part({ size = Vector3.new(0.6, 2.4, 0.3), color = cW, mat = "Fabric", life = 2.5 })
				ears[i + 2] = S.part({ size = Vector3.new(0.35, 1.8, 0.1), color = cP, life = 2.5 })
			end
			S.loop(function(dt, tt)
				if not ears[1].Parent then
					return false
				end
				if not v.alive then
					return true
				end
				local q = G.pos(v)
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					local cf = CFrame.new(q + UP * 4 + Vector3.new(s * 0.6, 0, 0)) * CFrame.Angles(0, 0, s * (0.25 + 0.15 * math.sin(tt * 12)))
					ears[i].CFrame = cf
					ears[i + 2].CFrame = cf * CFrame.new(0, 0, -0.18)
				end
				if mini.Parent then
					S.place(mini, CFrame.new(S.ground(q) + UP * 0.5))
				end
				return true
			end, 2.5)
			for j = 1, 3 do
				G.after(0.45 * j, function()
					if not (S.alive(rec) and v.alive) then
						return
					end
					S.show("label", G.pos(v) + UP * 6, { tx = "HOP!", c = cP, size = 0.9 })
					S.hitOne(me, v, 2 * k, { knock = 2, up = 13, bag = rec })
				end, "pantofole hop")
			end
			G.after(1.9, function()
				if not (S.alive(rec) and v.alive) then
					return
				end
				S.show("label", G.pos(v) + UP * 6, { tx = "PLOF!", c = cW, size = 1.2 })
				S.show("glyphs", G.pos(v) + UP * 4, { tx = "*", c = cP, n = 3 })
				S.hitOne(me, v, 4 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = rec })
				S.fade(mini, 0.4)
				for i = 1, 4 do
					S.fade(ears[i], 0.4)
				end
			end, "pantofole plof")
		end, "pantofole calza")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 30,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return slipper(me, t, rec)
				end,
			}
		end,
	}
end
