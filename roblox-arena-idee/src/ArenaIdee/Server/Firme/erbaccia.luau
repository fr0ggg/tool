-- ERBACCIA (stella Q, trap): le erbacce che invadono tutto e ti bloccano restano. In piu' ai piedi del
-- nemico spunta un ciuffetto d'erbaccia, "CUCU'!", e si rintana. Ma non se ne va mai: rispunta e ogni
-- volta si MOLTIPLICA. "SIAMO DUE!", poi si rintanano ancora... e "SIAMO QUATTRO! INVASIONE!": quattro
-- ciuffi gli saltano su tutt'attorno insieme e lo frustano con le foglie (ogni volta il cerchio a terra
-- e' l'avviso). Alla fine si rintanano ridacchiando: "TORNEREMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WEED = Color3.fromRGB(110, 130, 40)
	local NT, NB = 4, 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WEED
			local cD = item.colors[2] or Color3.fromRGB(50, 90, 35)
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local tufts = {}
				for i = 1, NT do
					local tf = { pos = P, y = -4, s = 1, whip = 0, b = {} }
					for j = 1, NB do
						tf.b[j] = S.part({ size = Vector3.new(0.5, 3, 0.15), color = (j % 2 == 0) and cD or cW, mat = "Grass", life = L })
					end
					tufts[i] = tf
				end
				S.loop(function(dt, t)
					if not tufts[1].b[1].Parent then
						return false
					end
					for i = 1, NT do
						local tf = tufts[i]
						local s = tf.s
						for j = 1, NB do
							local sway = math.sin(t * 5 + i + j) * 0.15 + tf.whip * math.sin(t * 30 + j)
							tf.b[j].Size = Vector3.new(0.5 * s, 3 * s, 0.15 * s)
							tf.b[j].CFrame = CFrame.new(tf.pos + UP * tf.y) * CFrame.Angles(0, j * 2 * math.pi / NB + i, 0) * CFrame.Angles(0.35 + sway, 0, 0) * CFrame.new(0, 1.5 * s, 0)
						end
					end
					return S.alive(rec)
				end, L)
				-- fa spuntare i ciuffi da 1 a n nei posti dati, poi li rintana
				local function pop(n, spots, size)
					for i = 1, n do
						local tf = tufts[i]
						tf.pos = spots[i]
						tf.s = size
						S.anim(0.18, function(a)
							tf.y = -4 * size * (1 - S.ease.back(a))
						end)
						S.fx("uproot", { pos = spots[i], r = 1.2 })
					end
				end
				local function duck(n)
					for i = 1, n do
						local tf = tufts[i]
						tf.whip = 0
						S.anim(0.2, function(a)
							tf.y = -4 * tf.s * a
						end)
					end
				end
				S.warn(P, 3, 0.6, c)
				local rounds = {
					{ t = 0.6, n = 1, r = 3, size = 1, txt = "CUCU'!", dmg = 3, spots = { P } },
					{ t = 1.5, n = 2, r = 5, size = 1.3, txt = "SIAMO DUE!", dmg = 4, spots = { P + side * 2.2, P - side * 2.2 } },
					{ t = 2.5, n = 4, r = 6, size = 1.8, txt = "SIAMO QUATTRO! INVASIONE!", dmg = 8, spots = { P + side * 3, P - side * 3, P + d * 3, P - d * 3 } },
				}
				for ri = 1, #rounds do
					local R = rounds[ri]
					G.after(R.t, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						pop(R.n, R.spots, R.size)
						S.say(P + UP * (5 + ri), R.txt, cW, 0.6)
						if ri < #rounds then
							S.hit(u, P, R.r, R.dmg * k, { stun = 0.3, up = 6, fx = item.fx, bag = rec })
							G.after(0.3, function()
								duck(R.n)
								local nx = rounds[ri + 1]
								S.warn(P, nx.r, nx.t - R.t - 0.3, c)
							end, "erbaccia giu'")
						else
							for i = 1, R.n do
								tufts[i].whip = 0.4
							end
							S.show("label", P + UP * 7, { tx = "FRUSH FRUSH!", c = cD, size = 1.2 })
							local _, list = S.hit(u, P, R.r, R.dmg * k, { knock = 18, up = 10, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "slow", 1.5)
							end
						end
					end, "erbaccia spunta")
				end
				G.after(3.0, function()
					S.say(P + UP * 4, "TORNEREMO!", cW, 0.5)
					duck(NT)
				end, "erbaccia ciao")
			end, "erbaccia")
		end,
	}
end
