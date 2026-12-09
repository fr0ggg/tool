-- NERO DI SEPPIA (stella T, buff): la forchettata di pasta nera che ti fa sparire nel buio resta. In piu' sopra
-- il nemico cade dall'alto una goccia d'inchiostro gigante, "PLIC...", e a terra si apre una MACCHIA nera
-- tonda (il cerchio avvisa): "SPLOT!". Ma la macchia e' un buco da cartone animato: "OPS! UN BUCO!", e lui ci
-- sprofonda fino alle ginocchia. Qualche passo piu' in la' spunta una seconda macchia, "...E DI QUA!",
-- e "SPLOSH!": il nemico schizza fuori da li' come un tappo, in uno spruzzo d'inchiostro nero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(15, 15, 25)
	local NIGHT = Color3.fromRGB(30, 35, 80)
	local SHINE = Color3.fromRGB(120, 130, 200)
	local ND = 5

	local function blot(pos, cI, L)
		local b = { pos = pos, r = 0, main = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.1, 0.1), color = cI, life = L }), dots = {} }
		for i = 1, ND do
			local an = i * math.pi * 2 / ND + 0.4
			b.dots[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.1, 0.1), color = cI, life = L }), dir = Vector3.new(math.cos(an), 0, math.sin(an)), f = 0.6 + (i % 3) * 0.25 }
		end
		return b
	end

	local function place(b)
		local r = math.max(0.05, b.r)
		b.main.Size = Vector3.new(0.15, r * 2, r * 2)
		b.main.CFrame = CFrame.new(b.pos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
		for i = 1, ND do
			local q = b.dots[i]
			local s = math.max(0.05, r * 0.35 * q.f)
			q.p.Size = Vector3.new(0.12, s, s)
			q.p.CFrame = CFrame.new(b.pos + q.dir * r * (1.05 + q.f * 0.3) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or INK
		local cN = item.colors[2] or NIGHT
		local c = G.fxColor(item.fx, SHINE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local Q = S.ground(P + d * 7)
		local L = 3
		local b1 = blot(P, cI, L)
		local b2 = blot(Q, cI, L)
		local drop = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.1, 1.6), color = cI, life = L, cf = CFrame.new(P + UP * 16) })
		S.loop(function(dt, t)
			if not b1.main.Parent then
				return false
			end
			place(b1)
			place(b2)
			return u.alive
		end, L)
		S.warn(P, 3.2, 0.6, c)
		S.say(P + UP * 8, "PLIC...", cN, 0.5)
		S.fly(drop, drop.Position, P + UP * 0.6, 0.55, 0)
		S.seq({
			{ 0.6, function()
				S.remove(drop)
				S.anim(0.15, function(a)
					b1.r = 3.2 * S.ease.back(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOT!", c = cN, size = 1.1 })
				S.fx("pit", { pos = P, r = 3 })
				S.say(P + UP * 8, "OPS! UN BUCO!", cN, 0.7)
				S.hit(u, P, 3.2, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
			end },
			{ 0.9, function()
				S.anim(0.2, function(a)
					b2.r = 2.4 * S.ease.back(a)
				end)
				S.say(Q + UP * 5, "...E DI QUA!", cN, 0.6)
				S.warn(P - d * 3, 6.6, 0.7, c)
				S.warn(Q, 2.4, 0.7, c)
			end },
			{ 1.6, function()
				local col = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.2, 2.2), color = cI, life = 0.9, cf = CFrame.new(Q) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.3, function(a)
					local h = 0.5 + 8 * S.ease.out(a)
					col.Size = Vector3.new(h, 2.2, 2.2)
					col.CFrame = CFrame.new(Q + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				end, function()
					S.fade(col, 0.4)
				end)
				S.show("props", Q + UP * 3, { c = cI, c2 = cN, n = 10, mode = "ball" })
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 9, { tx = "SPLOSH!", c = SHINE, size = 1.3 })
				S.show("tint", e, { c = cI, dur = 0.8 })
				-- centro dietro al nemico: la spinta lo porta verso la seconda macchia
				S.hit(u, P - d * 3, 6.6, 7 * k, { knock = 30, up = 18, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.anim(0.5, function(a)
					b1.r = 3.2 * (1 - a)
					b2.r = 2.4 * (1 - a)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "nero_di_seppia")
		end,
	}
end
