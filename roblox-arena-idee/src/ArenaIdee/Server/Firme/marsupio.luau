-- MARSUPIO (stella K, buff): mani libere e gambe leggerissime come sempre. In piu' il marsupio si sgancia
-- dalla tua vita e vola dal nemico con la cinghia che si allunga come un elastico. Gli fa un giro attorno
-- alla pancia (cerchio d'avviso) e "CLIC!": la fibbia si chiude e lo blocca. La cinghia si tende, trema...
-- "SBENG!": l'elastico lo strattona verso di te e il marsupio torna al suo posto, "ZIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local PINK = Color3.fromRGB(240, 60, 170)
	local N = 8

	local function lasso(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			S.say(u.model, "TUTTO A PORTATA DI MANO!", item.colors[2] or PINK, 0.8)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local life = 2.9
		local body = S.part({ size = Vector3.new(1.6, 0.9, 0.8), color = cB, mat = "Fabric", life = life })
		local zip = S.part({ size = Vector3.new(1.5, 0.12, 0.85), color = cP, neon = true, life = life })
		local strap = S.part({ size = Vector3.new(0.25, 0.12, 1), color = cP, life = life })
		local loop = {}
		for i = 1, N do
			loop[i] = S.part({ size = Vector3.new(0.3, 0.3, 1.1), color = cP, transp = 1, life = life })
		end
		local W = P + UP * 2.6
		local st = { pos = G.pos(u) + UP * 0.5, r = 2.4, ring = 0, shake = 0, back = false }
		S.loop(function(dt, t)
			if not (body.Parent and u.alive) then
				return false
			end
			local waist = G.pos(u) + UP * 0.3
			if st.back then
				st.pos = st.pos:Lerp(waist, math.min(1, (dt or 0.03) * 12))
			end
			local p = st.pos + Vector3.new(0, math.sin(t * 60) * st.shake, 0)
			local cf = CFrame.lookAt(p, p + d)
			body.CFrame = cf
			zip.CFrame = cf * CFrame.new(0, 0.4, 0)
			local L = (p - waist).Magnitude
			if L > 0.3 then
				strap.Size = Vector3.new(0.25, 0.12 + st.shake, L)
				strap.CFrame = CFrame.lookAt((p + waist) / 2, p)
			end
			for i = 1, N do
				local a = (i / N) * math.pi * 2
				local q = W + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
				loop[i].Transparency = (i / N <= st.ring) and 0 or 1
				loop[i].Size = Vector3.new(0.3, 0.3, st.r * 0.85)
				loop[i].CFrame = CFrame.lookAt(q, q + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			return t < life
		end, life)
		S.say(u.model, "MARSUPIO, VAI!", cP, 0.6)
		-- vola dal nemico, poi gli gira attorno alla pancia
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(W + d * 2.4, a) + UP * math.sin(a * math.pi) * 3
		end)
		S.warn(P, 3, 0.95, c)
		S.seq({
			{ 0.4, function()
				S.anim(0.5, function(a)
					local ang = math.atan2(-d.Z, -d.X) + a * math.pi * 2
					st.pos = W + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.4
					st.ring = a
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.r = 2.4 - 1.3 * a
				end)
				S.show("label", P + UP * 6, { tx = "CLIC!", c = cP, size = 1 })
				S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
			end },
			-- la cinghia si tende e trema
			{ 1.15, function()
				st.shake = 0.15
				S.say(body, "TIRA... TIRA...", cB, 0.6)
				S.warn(P, 3.2, 0.6, c)
			end },
			{ 1.75, function()
				st.shake = 0
				st.back = true
				st.ring = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBENG!", c = c, size = 1.4 })
				S.fx("line", { c = cP, from = W, to = G.pos(u) + UP * 0.3, w = 0.4 })
				S.shake(P, 0.5)
				-- il colpo parte da dietro al nemico: la spinta lo porta verso di te
				S.hit(u, P + d * 2.5, 4.5, 8 * k, { knock = 38, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				if u.alive then
					S.say(u.model, "ZIP!", cP, 0.5)
					S.show("sparkle", u.model, { c = cP, n = 8 })
				end
				S.fade(body, 0.4)
				S.fade(zip, 0.4)
				S.fade(strap, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			lasso(ps, item)
		end,
	}
end
