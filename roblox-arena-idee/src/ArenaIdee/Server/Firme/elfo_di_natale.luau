-- ELFO DI NATALE (stella D): gli elfi normali restano. Ogni tanto un elfo tira fuori un foglio piegato a
-- fisarmonica: "CATENELLA!". La catena di omini di carta si apre a scatti, un omino dopo l'altro, fino ai
-- piedi del nemico (il cerchio e' l'avviso). Poi gli omini, tenendosi per mano, tirano un calcetto in fila
-- come un'onda, "HOP! HOP! HOP!", e l'ultimo, quello davanti al nemico, lo spedisce via: "CALCIO DI CARTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 50)
	local GREEN = Color3.fromRGB(40, 150, 70)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local N = 6

	local function chain(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local cols = { G.fxColor(item.fx, item.colors[2] or RED), item.colors[3] or GREEN, GOLD }
		S.hold(me, 2.6)
		S.say(me.model, "CATENELLA!", GOLD, 0.8)
		S.pose(me.model, "ArmR", CFrame.Angles(-1.4, 0, 0), 0.2)
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local dist = math.max(4, (P - A).Magnitude - 1.5)
		local gap = dist / N
		local L = 2.8
		local dolls = {}
		for i = 1, N do
			dolls[i] = {
				body = S.part({ size = Vector3.new(gap * 0.95, 2.4, 0.12), color = cols[(i - 1) % 3 + 1], life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cols[i % 3 + 1], life = L }),
				open = 0,
				kick = 0,
			}
		end
		-- la striscia di carta da cui si apre la catena
		local strip = S.part({ size = Vector3.new(0.9, 0.06, dist), color = GOLD, neon = true, transp = 0.6, life = 1.3, cf = S.face(A + d * (dist / 2) + UP * 0.06, d) })
		S.loop(function(dt, tt)
			if not (dolls[1].body.Parent and me.alive) then
				return false
			end
			for i = 1, N do
				local dl = dolls[i]
				local q = A + d * (gap * (i - 0.5)) * dl.open + d * 0.8
				local cf = S.face(q, d) * CFrame.Angles(0, (1 - dl.open) * math.pi / 2 * ((i % 2 == 0) and 1 or -1), 0)
				cf = cf * CFrame.new(0, 1.2 + dl.kick * 1.2, 0) * CFrame.Angles(-dl.kick * 0.6, 0, 0)
				dl.body.CFrame = cf
				dl.head.CFrame = cf * CFrame.new(0, 1.6, 0)
			end
			return true
		end, L)
		for i = 1, N do
			G.after(0.15 + i * 0.1, function()
				S.anim(0.18, function(a)
					dolls[i].open = S.ease.back(a)
				end)
				S.show("label", A + d * (gap * i) + UP * 4, { tx = "FRT!", c = cols[(i - 1) % 3 + 1], size = 0.6 })
			end, "elfo apre")
		end
		local T
		G.after(0.95, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			T = (t and t.alive) and S.ground(G.pos(t)) or P
			S.warn(T, 3.6, 1.0, cols[1])
			S.pose(me.model, "ArmR", CFrame.new(), 0.3)
		end, "elfo mira")
		for i = 1, N do
			G.after(1.1 + i * 0.12, function()
				if not dolls[i].body.Parent then
					return
				end
				S.anim(0.22, function(a)
					dolls[i].kick = math.sin(a * math.pi)
				end)
				if i % 2 == 1 then
					S.say(dolls[i].head, "HOP!", GOLD, 0.35)
				end
			end, "elfo calcetto")
		end
		G.after(1.1 + N * 0.12 + 0.1, function()
			if not (T and S.alive(rec) and me.alive) then
				return
			end
			S.show("label", T + UP * 6, { tx = "CALCIO DI CARTA!", c = GOLD, size = 1.2 })
			S.show("confetti", T + UP * 3, { n = 25 })
			S.hit(me, T, 3.6, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
			for i = 1, N do
				S.fade(dolls[i].body, 0.5)
				S.fade(dolls[i].head, 0.5)
			end
		end, "elfo calcio")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 22,
				pause = 3,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) or (rec.wrapUntil and G.now() < rec.wrapUntil) then
						return false
					end
					rec.wrapUntil = G.now() + 6
					chain(me, t, rec)
					return true
				end,
			}
		end,
	}
end
