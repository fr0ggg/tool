-- HEADBANGING (stella K, aura): scuoti la testa e chi ti sta vicino resta stordito, come sempre. In piu'
-- anche il PAVIMENTO va a tempo con te: tra te e il nemico si alza una fila di lastre nere col bordo rosso
-- che "annuiscono" una dopo l'altra, un'onda che corre fino a lui sempre piu' veloce: "UN! DUE! TRE!".
-- Al "QUATTRO!" sei lastre attorno al nemico scattano su tutte insieme come una corona che si chiude:
-- "HEADBANG!", e lui vola in aria stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 28, 34)
	local RED = Color3.fromRGB(235, 40, 50)
	local N, NR = 7, 6

	local function nod(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or BLACK
		local cE = item.colors[2] or RED
		local c = G.fxColor(item.fx, cE)
		local A = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude
		local life = 3
		local slabs = {}
		-- una lastra: incernierata sul bordo dietro, il bordo davanti (rosso) si alza come una testa che annuisce
		local function slab(pos, look, w)
			local o = { cf = S.face(pos, look), tilt = 0, y = -1.2 }
			o.body = S.part({ size = Vector3.new(w, 0.4, 1.8), color = cS, mat = "Slate", life = life })
			o.edge = S.part({ size = Vector3.new(w, 0.45, 0.25), color = cE, neon = true, life = life })
			slabs[#slabs + 1] = o
			return o
		end
		local line = {}
		for i = 1, N do
			local f = 2.5 + (dist - 5) * (i - 1) / (N - 1)
			line[i] = slab(A + d * math.max(2, f), d, 2.6)
		end
		local ring = {}
		for i = 1, NR do
			local a = i * math.pi * 2 / NR
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.6
			ring[i] = slab(q, G.flatDir(q, P), 2.4)
		end
		S.loop(function(dt, t)
			if not slabs[1].body.Parent then
				return false
			end
			for i = 1, #slabs do
				local o = slabs[i]
				local cf = o.cf * CFrame.new(0, 0.2 + o.y, 0.9) * CFrame.Angles(o.tilt, 0, 0) * CFrame.new(0, 0, -0.9)
				o.body.CFrame = cf
				o.edge.CFrame = cf * CFrame.new(0, 0.03, -0.8)
			end
			return t < life - 0.1
		end, life)
		for i = 1, #slabs do
			local o = slabs[i]
			S.anim(0.3, function(a)
				o.y = -1.2 * (1 - S.ease.out(a))
			end)
		end
		local function bang(o, amp, t)
			S.anim(t, function(a)
				o.tilt = amp * math.sin(a * math.pi)
			end)
		end
		S.warn(P, 4.6, 2.1, c)
		local words = { "UN!", "DUE!", "TRE!" }
		local beats = { 0.35, 0.85, 1.25 }
		local gaps = { 0.07, 0.05, 0.035 }
		for b = 1, 3 do
			G.after(beats[b], function()
				if not u.alive then
					return
				end
				S.say(u.model, words[b], c, 0.45)
				for i = 1, N do
					G.after((i - 1) * gaps[b], function()
						bang(line[i], 0.55 + b * 0.12, 0.22)
					end, "headbanging onda")
				end
				G.after(N * gaps[b], function()
					if not u.alive then
						return
					end
					for i = 1, NR do
						bang(ring[i], 0.25, 0.2)
					end
					S.show("ring", P + UP * 0.3, { c = cE, r = 4, dur = 0.3 })
					S.hit(u, P, 4.6, 2.5 * k, { knock = 0, fx = item.fx, bag = bag })
				end, "headbanging arrivo")
			end, "headbanging battuta")
		end
		S.seq({
			{ 1.6, function()
				S.warn(P, 4.6, 0.6, Color3.fromRGB(255, 230, 80))
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.say(u.model, "QUATTRO!", c, 0.5)
				for i = 1, NR do
					bang(ring[i], 1.2, 0.4)
				end
				S.show("label", P + UP * 6, { tx = "HEADBANG!", c = cE, size = 1.3 })
				S.shake(P, 0.6)
				S.show("glyphs", P + UP * 2, { tx = "!?", c = cE, n = 6, mode = "burst" })
				S.hit(u, P, 4.6, 7 * k, { knock = 8, up = 22, stun = 1, fx = item.fx, bag = bag })
			end },
			{ 2.55, function()
				for i = 1, #slabs do
					S.fade(slabs[i].body, 0.4)
					S.fade(slabs[i].edge, 0.4)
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
				nod(ps, item)
			end, "headbanging")
		end,
	}
end
