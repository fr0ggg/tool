-- CRIC (stella Q, trap): il cric che scatta sotto i piedi resta. In piu' sotto il nemico si accende una
-- grande PIASTRELLA quadrata e dal bordo spunta un cric rosso con la manovella: "CRIC... CRIC... CRIC...",
-- a ogni giro un lato della piastrella si alza come un'auto in officina e lui comincia a scivolare. Poi la
-- manovella gira da sola a tutta, "VRRRR!": la piastrella si impenna e lo fa scivolare giu' come da uno
-- scivolo, "WHEEE!", e alla fine ricade di piatto: "TUMP!" (piastrella e cerchi sono l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TILE = Color3.fromRGB(200, 195, 185)
	local STEEL = Color3.fromRGB(160, 165, 175)
	local SZ = 8 -- lato della piastrella
	local LB = 2.8 -- lunghezza dei bracci del cric

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local E = P + d * (SZ / 2) -- cardine: il lato lontano
				local N = P - d * (SZ / 2 + 0.6) -- il cric sotto il lato vicino
				local tile = S.part({ size = Vector3.new(SZ, 0.4, SZ), color = TILE, mat = "Slate", life = L })
				local edge = S.part({ size = Vector3.new(SZ, 0.45, 0.4), color = c, neon = true, life = L })
				local arms = {}
				for i = 1, 4 do
					arms[i] = S.part({ size = Vector3.new(0.35, 0.35, LB), color = cR, mat = "Metal", life = L })
				end
				local screw = S.part({ size = Vector3.new(0.25, 0.25, 1), color = STEEL, mat = "Metal", life = L })
				local crank = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = STEEL, mat = "Metal", life = L })
				local st = { b = 0, spin = 0 }
				local function seg(p, a, b)
					p.Size = Vector3.new(0.35, 0.35, math.max(0.2, (b - a).Magnitude))
					p.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
				S.loop(function()
					if not tile.Parent then
						return false
					end
					local cb, sb = math.cos(st.b), math.sin(st.b)
					local up = UP * cb + d * sb
					local center = E - d * (SZ / 2) * cb + UP * ((SZ / 2) * sb + 0.2)
					local cf = CFrame.fromMatrix(center, side, up)
					tile.CFrame = cf
					edge.CFrame = cf * CFrame.new(0, 0.05, SZ / 2 - 0.2)
					-- il cric a pantografo: alto quanto il lato sollevato
					local H = math.max(0.7, SZ * sb + 0.4)
					local w = math.sqrt(math.max(0.04, LB * LB - (H / 2) * (H / 2)))
					local B0, T0 = N, N + UP * H
					local l, r = N + side * w + UP * (H / 2), N - side * w + UP * (H / 2)
					seg(arms[1], B0, l)
					seg(arms[2], B0, r)
					seg(arms[3], T0, l)
					seg(arms[4], T0, r)
					local ce = r - side * 1.2
					screw.Size = Vector3.new(0.25, 0.25, (ce - l).Magnitude)
					screw.CFrame = CFrame.lookAt((l + ce) / 2, ce)
					crank.CFrame = CFrame.lookAt(ce, ce - side) * CFrame.Angles(0, 0, st.spin) * CFrame.new(0, 0.8, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, SZ / 2, 1.0, c)
				-- chi e' sulla piastrella scivola verso il lato basso (spinta da te verso di lui)
				local function slide(r, dmg, opts)
					local list = S.targets(u.team, P, r)
					for i = 1, #list do
						S.hitOne(u, list[i].u, dmg, opts)
					end
				end
				local function cric(t0, n)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local b0 = st.b
						S.anim(0.25, function(a)
							st.b = b0 + math.rad(7) * a
							st.spin = st.spin + 0.4
						end)
						S.say(N + UP * 4, "CRIC...", cR, 0.4)
						slide(5, 2 * k, { knock = 6, fx = item.fx, bag = rec })
					end, "cric giro")
				end
				cric(0.55, 1)
				cric(0.9, 2)
				cric(1.25, 3)
				S.seq({
					{ 1.5, function()
						S.say(N + UP * 5, "VRRRR!", cR, 0.5)
						S.warn(P, SZ / 2 + 1, 0.6, c)
						S.warn(P + d * 7, 4.5, 1.15, c)
					end },
					{ 1.6, function()
						local b0 = st.b
						S.anim(0.5, function(a)
							st.b = b0 + (math.rad(42) - b0) * S.ease.out(a)
							st.spin = st.spin + 1.2
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "WHEEE!", c = c, size = 1.1 })
						slide(6, 8 * k, { knock = 30, up = 6, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						local b0 = st.b
						S.anim(0.25, function(a)
							st.b = b0 * (1 - S.ease.bounce(a))
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + d * 7 + UP * 6, { tx = "TUMP!", c = cR, size = 1.2 })
						S.fx("thud", { pos = P, r = 5 })
						S.shake(P, 0.4)
						S.hit(u, P + d * 7, 4.5, 4 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.85, function()
						S.fade(tile, 0.3)
						S.fade(edge, 0.3)
						S.fade(screw, 0.3)
						S.fade(crank, 0.3)
						for i = 1, 4 do
							S.fade(arms[i], 0.3)
						end
					end },
				})
			end, "cric")
		end,
	}
end
