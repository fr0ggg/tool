-- UNICORNO DI PELUCHE (stella M, summon): l'unicornino di pezza ti rimette in sesto come sempre. Ogni tanto
-- si apre la cerniera sul pancino, "ZIP!", e sputa una fila di batuffoli d'imbottitura pastello che rotolano
-- fino al nemico e gli si appiccicano ai piedi, "PUF PUF!" (la corsia e il cerchio sono l'avviso): lo
-- rallentano. Poi l'unicorno si accorge di essere vuoto e fa "SLUUURP!": risucchia tutti i batuffoli, che
-- tornano indietro trascinando il nemico verso di lui. Si gonfia tondo tondo ("PIENO!") e tu guarisci.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLUFF = { Color3.fromRGB(255, 200, 225), Color3.fromRGB(215, 190, 255), Color3.fromRGB(255, 250, 245) }
	local N = 5

	local function stuff(me, t, rec)
		local u = S.owner(rec)
		local model = me.model
		if not (S.alive(rec) and u and u.alive and me.alive and model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or FLUFF[1]
		local c = G.fxColor(item.fx, item.colors[2] or FLUFF[2])
		local P = S.ground(G.pos(t))
		local O = S.ground(me.pos)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local dist = math.max(3, (P - O).Magnitude)
		local okS, sc0 = pcall(function()
			return model:GetScale()
		end)
		local sc = (okS and type(sc0) == "number") and math.max(0.2, sc0) or 1
		S.hold(me, 2.6)
		S.say(model, "ZIP!", cP, 0.6)
		local lane = S.part({ size = Vector3.new(2.4, 0.06, dist), color = c, neon = true, transp = 0.6, life = 1.5, cf = S.face(O:Lerp(P, 0.5) + UP * 0.08, d) })
		S.warn(P, 3.4, 0.9, c)
		local puffs = {}
		local mouth = O + d * 1 + UP * 1.2
		for i = 1, N do
			local b = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = FLUFF[(i - 1) % 3 + 1], mat = "Fabric", life = 2.8 })
			b.CFrame = CFrame.new(mouth)
			puffs[i] = b
			local a0 = i * 2 * math.pi / N
			local spotI = (i == N) and (P + UP * 0.6) or (P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 1.6 + UP * 0.6)
			G.after((i - 1) * 0.08, function()
				S.fly(b, mouth, spotI, 0.5, 2.5, nil, 2)
			end, "unicorno batuffolo")
		end
		G.after(0.9, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 4, { tx = "PUF PUF!", c = cP, size = 0.9 })
			S.hit(me, P, 3.4, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
			S.warn(P, 3.4, 0.7, c)
			S.say(model, "OPS... SONO VUOTO!", cP, 0.6)
		end, "unicorno puf")
		G.after(1.65, function()
			if lane.Parent then
				S.fade(lane, 0.2)
			end
			if not (S.alive(rec) and u.alive and me.alive) then
				return
			end
			S.show("label", O + UP * 5, { tx = "SLUUURP!", c = c, size = 1.3 })
			S.show("ring", P + UP, { c = cP, r = 3.4, dur = 0.3 })
			-- tirato verso l'unicorno: il colpo parte da dietro il nemico
			S.sweep(me, P + d * 3 + UP, O + d * 1.5 + UP, 2.2, 6 * k, { knock = 26, fx = item.fx, bag = rec }, {})
			for i = 1, N do
				local b = puffs[i]
				if b.Parent then
					S.fly(b, b.Position, O + UP * 1.2, 0.3, 1, function()
						S.remove(b)
					end)
				end
			end
		end, "unicorno slurp")
		G.after(1.95, function()
			if not (me.alive and me.model) then
				return
			end
			S.grow(me.model, sc, sc * 1.35, 0.25)
			S.say(me.model, "PIENO!", cP, 0.6)
			S.show("sparkle", me.model, { c = FLUFF[2], n = 8 })
			if u.alive then
				G.heal(u, 8 * k)
			end
			G.after(0.5, function()
				if me.alive and me.model then
					S.grow(me.model, sc * 1.35, sc, 0.3)
				end
			end, "unicorno sgonfia")
		end, "unicorno pieno")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 34,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return stuff(me, t, rec)
				end,
			}
		end,
	}
end
