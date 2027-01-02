-- MEDUSA SPAZIALE (stella L, summon): le due meduse fluttuano e fulminano dall'alto come sempre. Ogni tanto
-- la prima si mette sopra il nemico e pulsa: "BIMBI, TUTTI GIU'!". Dalla campana escono cinque MEDUSINE
-- che scendono piano piano ondeggiando, come semi di soffione, ognuna verso il suo puntino luminoso per
-- terra (l'avviso): toccano terra e fanno "PLIP!", l'ultima proprio sotto di lui. Poi la mamma medusa
-- si illumina tutta e manda giu' un'onda di luce: "BLOOOP!", che lo fa saltare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROSA = Color3.fromRGB(255, 90, 200)
	local CIANO = Color3.fromRGB(90, 230, 255)

	local function babies(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or ROSA
		local cC = item.colors[2] or CIANO
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(target))
		local L = 3.2
		S.hold(me, L)
		S.say(me.model, "BIMBI, TUTTI GIU'!", cR, 0.8)
		local a0 = me.pos
		local over = S.ground(P + G.flatDir(P, me.pos) * 2)
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = a0:Lerp(over, S.ease.out(a))
			end
		end)
		local spots = {}
		for i = 1, 4 do
			local ang = i * math.pi / 2 + 0.4
			spots[i] = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5)
		end
		spots[5] = P
		for i = 1, 5 do
			G.after(0.5 + (i - 1) * 0.2, function()
				if not (S.alive(rec) and me.alive and u.alive) then
					return
				end
				local col = (i % 2 == 0) and cR or cC
				local top = me.pos + UP * ((me.hover or 6) + 1)
				local bell = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.8, 1.3), color = col, neon = true, transp = 0.2, life = 1.3, cf = CFrame.new(top) })
				local tail = S.part({ size = Vector3.new(0.12, 1.2, 0.12), color = col, neon = true, transp = 0.4, life = 1.3, cf = CFrame.new(top - UP * 0.8) })
				local to = spots[i] + UP * 0.6
				S.warn(spots[i], 2.8, 0.85, col)
				S.anim(0.9, function(a)
					if not bell.Parent then
						return
					end
					local q = top:Lerp(to, a) + Vector3.new(math.sin(a * 9 + i) * 0.8, 0, math.cos(a * 7 + i) * 0.5)
					local squash = 1 + math.sin(a * 20) * 0.2
					bell.Size = Vector3.new(1.3 * squash, 0.8 / squash, 1.3 * squash)
					bell.CFrame = CFrame.new(q)
					tail.CFrame = CFrame.new(q - UP * 0.8) * CFrame.Angles(0, 0, math.sin(a * 12) * 0.4)
				end, function()
					S.remove(bell)
					S.remove(tail)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("pop", { c = col, pos = to, r = 1.6 })
					S.show("label", to + UP * 3, { tx = "PLIP!", c = col, size = 0.6 })
					S.hit(u, spots[i], 2.8, 2 * k, { knock = 3, fx = item.fx, bag = rec })
				end)
			end, "medusine")
		end
		G.after(1.75, function()
			if S.alive(rec) and me.alive then
				S.warn(P, 4, 0.75, c)
				S.show("sparkle", me.model, { c = cR, n = 8 })
			end
		end, "medusa carica")
		G.after(2.5, function()
			if not (S.alive(rec) and u.alive and me.alive) then
				return
			end
			S.show("label", P + UP * 7, { tx = "BLOOOP!", c = cR, size = 1.3 })
			S.show("ring", P + UP * 0.5, { c = c, r = 4, dur = 0.4 })
			S.fx("beamhit", { c = c, pos = P })
			S.hit(u, P, 4, 7 * k, { knock = 8, up = 16, stun = 0.4, fx = item.fx, bag = rec })
			S.say(me.model, "BRAVI BIMBI!", cC, 0.7)
		end, "medusa onda")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.msN = (rec.msN or 0) + 1
			if rec.msN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 42,
				pause = 3,
				next = G.now() + 0.6,
				fn = function(me, t)
					return babies(me, t, rec)
				end,
			}
		end,
	}
end
