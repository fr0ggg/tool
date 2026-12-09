-- FARFALLE NELLO STOMACO (stella N, aura): sei cosi' emozionato che anche i nemici restano incantati, come
-- sempre. In piu' attorno alla tua pancia svolazzano le farfalline dell'emozione, "FRFRFR...": "OH NO, CHE
-- AGITAZIONE!". Si fanno coraggio, prendono una LETTERINA ROSA col cuoricino e la portano al nemico con un
-- volo tutto tremolante, "P-PER TE...". Sopra di lui (il cerchio e' l'avviso) la busta si apre e scoppia in
-- cuori: "VUOI ESSERE MIO AMICO?". Il nemico resta incantato e le farfalline gli ballano attorno alla testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local PAPER = Color3.fromRGB(255, 225, 235)
	local HEART = Color3.fromRGB(230, 40, 90)
	local NB = 5

	local function letter(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or HEART
		local c = G.fxColor(item.fx, c1)
		local L = 3.8
		local P = S.ground(G.pos(e))
		local bf = {}
		for i = 1, NB do
			bf[i] = {
				b = S.part({ size = Vector3.new(0.15, 0.15, 0.5), color = Color3.fromRGB(60, 40, 50), life = L }),
				l = S.part({ size = Vector3.new(0.6, 0.05, 0.55), color = (i % 2 == 0) and c2 or c1, life = L }),
				r = S.part({ size = Vector3.new(0.6, 0.05, 0.55), color = (i % 2 == 0) and c2 or c1, life = L }),
			}
		end
		local env = S.part({ size = Vector3.new(1.6, 1.05, 0.12), color = PAPER, mat = "Fabric", life = L, transp = 1 })
		local flap = S.part({ size = Vector3.new(1.6, 0.55, 0.1), color = PAPER, mat = "Fabric", life = L, transp = 1 })
		local seal = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.15), color = c2, life = L, transp = 1 })
		-- mode: "pancia" attorno a te, "posta" attorno alla busta, "ballo" attorno al nemico
		local st = { mode = "pancia", ep = G.pos(u) + UP * 2, open = 0, tgt = nil }
		S.loop(function(dt, t)
			if not env.Parent then
				return false
			end
			local cn, rad = G.pos(u) + UP * 0.3, 1.6
			if st.mode == "posta" then
				cn, rad = st.ep, 1.2
			elseif st.mode == "ballo" then
				cn = (st.tgt and st.tgt.alive) and (G.pos(st.tgt) + UP * 2.6) or (P + UP * 6)
				rad = 1.8
			end
			for i = 1, NB do
				local a = t * 3 + i * (2 * math.pi / NB)
				local q = cn + Vector3.new(math.cos(a) * rad, math.sin(t * 7 + i) * 0.4, math.sin(a) * rad)
				local cf = CFrame.lookAt(q, q + Vector3.new(-math.sin(a), 0, math.cos(a)))
				local fl = math.sin(t * 22 + i) * 0.8
				bf[i].b.CFrame = cf
				bf[i].l.CFrame = cf * CFrame.Angles(0, 0, fl) * CFrame.new(-0.32, 0, 0)
				bf[i].r.CFrame = cf * CFrame.Angles(0, 0, -fl) * CFrame.new(0.32, 0, 0)
			end
			local ecf = CFrame.lookAt(st.ep, st.ep + G.flatDir(st.ep, G.pos(u))) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.15)
			env.CFrame = ecf
			flap.CFrame = ecf * CFrame.new(0, 0.52, 0) * CFrame.Angles(-math.rad(170) * st.open, 0, 0) * CFrame.new(0, -0.27, 0.02)
			seal.CFrame = ecf * CFrame.new(0, 0.2, -0.1)
			return u.alive
		end, L)
		S.show("label", G.pos(u) + UP * 4, { tx = "FRFRFR...", c = c1, size = 0.8 })
		S.say(G.pos(u) + UP * 5.5, "OH NO, CHE AGITAZIONE!", c1, 0.8)
		-- prendono la letterina e partono
		G.after(0.6, function()
			if not u.alive then
				return
			end
			st.mode = "posta"
			st.ep = G.pos(u) + UP * 2.5
			env.Transparency = 0
			flap.Transparency = 0
			seal.Transparency = 0
			S.say(env, "P-PER TE...", c1, 0.7)
			local from = st.ep
			local goal = P + UP * 6
			local fd = G.flatDir(from, goal)
			local side = Vector3.new(-fd.Z, 0, fd.X)
			S.anim(1.2, function(a)
				-- volo tremolante, a zig zag per l'emozione
				st.ep = from:Lerp(goal, S.ease.inOut(a)) + side * math.sin(a * 18) * 0.8 * (1 - a)
			end)
		end, "farfalle partono")
		G.after(1.0, function()
			if u.alive then
				S.warn(P, 4.2, 1.0, c)
			end
		end, "farfalle avviso")
		-- la busta si apre e scoppia in cuori
		G.after(1.8, function()
			S.anim(0.2, function(a)
				st.open = a
			end)
		end, "farfalle apre")
		G.after(2.0, function()
			if not u.alive then
				return
			end
			S.show("confetti", P + UP * 5, { c = c1, c2 = c2, n = 24, r = 4 })
			S.show("label", P + UP * 8, { tx = "VUOI ESSERE MIO AMICO?", c = c2, size = 1 })
			S.flash(P + UP * 3, c1, 6)
			local n, list = S.hit(u, P, 4.2, 12 * k, { knock = 15, up = 6, fx = item.fx, bag = bag })
			if n > 0 then
				st.tgt = list[1].u
				S.status(st.tgt, "charm", 1.5)
			end
			st.mode = "ballo"
			S.fade(env, 0.3)
			S.fade(flap, 0.3)
			S.fade(seal, 0.3)
		end, "farfalle cuori")
		G.after(3.3, function()
			for i = 1, NB do
				S.fade(bf[i].b, 0.4)
				S.fade(bf[i].l, 0.4)
				S.fade(bf[i].r, 0.4)
			end
		end, "farfalle via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				letter(ps, item)
			end, "farfalle_nello_stomaco")
		end,
	}
end
