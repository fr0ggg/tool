-- PIGIAMA A REAZIONE (stella M, move): il volo coi razzi del pigiama resta. Ma i due razzetti erano cuciti
-- male: "TIC! TIC!" saltano i punti e si SCUCIONO dalla schiena. Volano dal nemico tirandosi dietro il filo
-- del pigiama che si disfa e gli girano attorno avvolgendolo come un gomitolo ("GIRA GIRA!", il cerchio e'
-- l'avviso): resta impacchettato. Poi "RICUCITO!": i razzetti si scontrano su di lui e scoppiano in una
-- nuvola di lanugine, "PUFF!". Tu, ancora mezzo addormentato: "...CHI HA SPENTO LA LUCE?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(150, 200, 255)
	local YEL = Color3.fromRGB(255, 220, 90)
	local FLAME = Color3.fromRGB(255, 150, 60)

	local function unstitch(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or SKY
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local L = 3.4
		local rk = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			rk[i] = {
				s = s,
				body = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.9, 0.9), color = cA, mat = "Fabric", life = L }),
				band = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = cY, mat = "Fabric", life = L }),
				fire = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = FLAME, neon = true, life = L }),
				thread = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cY, neon = true, life = L }),
				pos = nil, free = false,
			}
		end
		local P = S.ground(G.pos(e))
		local st = { orbit = 0, r = 4, h = 2.5 }
		S.loop(function(dt, t)
			if not rk[1].body.Parent then
				return false
			end
			for i = 1, 2 do
				local o = rk[i]
				local back = (u.alive and u.root) and (u.root.CFrame * CFrame.new(o.s * 0.8, 0.5, 1)).Position or (o.pos or P)
				local p, look
				if not o.free then
					p = back
					look = p - UP
				elseif o.pos then
					p = o.pos
					look = o.last or (p - UP)
				else
					local a = st.orbit + (i - 1) * math.pi
					p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (st.h + math.sin(t * 6 + i) * 0.5)
					look = o.last or p
				end
				local dirv = p - look
				local cf = (dirv.Magnitude > 0.05) and CFrame.lookAt(p, p + dirv) or CFrame.new(p)
				o.last = p
				o.body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				o.band.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				o.fire.CFrame = cf * CFrame.new(0, 0, 1.2)
				o.fire.Size = Vector3.new(0.7, 0.7, 0.7) * (1 + 0.3 * math.sin(t * 40))
				-- il filo che si disfa: dalla tua schiena al razzetto
				local a0 = back
				o.thread.Transparency = o.free and 0 or 1
				o.thread.Size = Vector3.new(0.12, 0.12, math.max(0.1, (p - a0).Magnitude))
				o.thread.CFrame = CFrame.lookAt(a0:Lerp(p, 0.5), p)
			end
			return true
		end, L)
		S.say(u.model, "TIC! TIC!", cY, 0.5)
		S.seq({
			{ 0.3, function()
				S.say(u.model, "SI SCUCIONO!", cA, 0.6)
				if e.alive then
					P = S.ground(G.pos(e))
				end
				for i = 1, 2 do
					local o = rk[i]
					o.free = true
					local from = o.body.Position
					local to = P + Vector3.new(o.s * 4, 2.5, 0)
					o.pos = from
					S.anim(0.5, function(a)
						o.pos = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 4
					end, function()
						o.pos = nil
					end)
				end
			end },
			{ 0.75, function()
				S.say(P + UP * 6, "GIRA GIRA!", cY, 0.7)
				S.warn(P, 4, 0.75, c)
				S.anim(0.75, function(a)
					st.orbit = a * math.pi * 6
					st.r = 4 - 2 * a
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "IMPACCHETTATO!", c = cY, size = 0.9 })
				local _, list = S.hit(u, P, 4, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2)
				end
			end },
			{ 1.6, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.say(P + UP * 7, "RICUCITO!", cA, 0.6)
				S.warn(P, 5, 0.6, c)
				for i = 1, 2 do
					local o = rk[i]
					local from = P + Vector3.new(o.s * 2, 2.5, 0)
					o.pos = from
					S.anim(0.25, function(a)
						o.pos = from + UP * 4 * S.ease.out(a)
					end, function()
						S.anim(0.25, function(a)
							o.pos = (from + UP * 4):Lerp(P + UP * 1.5, a * a)
						end)
					end)
				end
			end },
			{ 2.2, function()
				for i = 1, 2 do
					local o = rk[i]
					for _, p in ipairs({ o.body, o.band, o.fire, o.thread }) do
						S.remove(p)
					end
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PUFF!", c = Color3.new(1, 1, 1), size = 1.4 })
				S.show("smoke", P + UP * 2, { c = Color3.fromRGB(245, 245, 250), n = 8 })
				S.fx("poof", { c = cA, pos = P + UP * 2, r = 4 })
				S.hit(u, P, 5, 8 * k, { knock = 16, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				if u.alive then
					S.say(u.model, "...CHI HA SPENTO LA LUCE?", cA, 0.8)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				unstitch(ps, item)
			end, "pigiama a reazione")
		end,
	}
end
