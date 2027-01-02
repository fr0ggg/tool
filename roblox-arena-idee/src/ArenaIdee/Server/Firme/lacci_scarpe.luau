-- LACCI DELLE SCARPE (stella Q, trap): i lacci slacciati dove si inciampa restano. In piu' sotto i piedi
-- del nemico un laccio gigante si annoda da solo in un grande FIOCCO, con due asole e due codine coi
-- puntalini (il cerchio e' l'avviso): "FIOCCO!". Poi le codine tirano, "TIRA LA CODINA!", le asole si
-- stringono di colpo verso il nodo e il fiocco si scioglie con uno schiocco: "ZIP!", e lui inciampa in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREY = Color3.fromRGB(150, 150, 160)
	local NS = 7

	local function bar(p, a, b)
		local m = (b - a).Magnitude
		p.Size = Vector3.new(0.35, 0.25, math.max(0.1, m))
		if m > 0.01 then
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WHITE
				local cG = item.colors[2] or GREY
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14)) + UP * 0.3
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 2.6
				local segs, tails, tips = {}, {}, {}
				for s = 1, 2 do
					segs[s] = {}
					for j = 1, NS do
						segs[s][j] = S.part({ color = cW, mat = "Fabric", life = L })
					end
					tails[s] = S.part({ color = cW, mat = "Fabric", life = L })
					tips[s] = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.45, 0.45), color = cG, mat = "Metal", life = L })
				end
				local knot = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cW, mat = "Fabric", life = L, cf = CFrame.new(P) })
				local st = { R = 0, tl = 0 }
				S.loop(function(dt, t)
					if not knot.Parent then
						return false
					end
					for s = 1, 2 do
						local sg = (s == 1) and 1 or -1
						local prev = P
						for j = 1, NS do
							local a = j / NS * 2 * math.pi
							local q = P + side * (sg * st.R * 1.3 * (1 - math.cos(a))) + d * (st.R * math.sin(a)) + UP * (0.15 * math.sin(t * 6 + j))
							bar(segs[s][j], prev, q)
							prev = q
						end
						local tip = P + (side * (sg * 0.7) - d) * st.tl
						bar(tails[s], P, tip)
						tips[s].CFrame = CFrame.lookAt(tip, tip + (tip - P)) * CFrame.Angles(0, math.pi / 2, 0)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.R = 2.4 * S.ease.back(a)
					st.tl = 2 * a
				end)
				S.say(P + UP * 5, "FIOCCO!", cW, 0.6)
				S.warn(P, 6, 1.1, c)
				S.seq({
					{ 0.6, function()
						S.say(P + UP * 5, "TIRA LA CODINA!", cG, 0.6)
						S.anim(0.5, function(a)
							st.tl = 2 + 3 * a
							st.R = 2.4 - 1.6 * a * a
						end)
					end },
					{ 1.1, function()
						st.R = 0.05
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "ZIP!", c = cW, size = 1.3 })
						S.show("ring", P, { c = cW, r = 5, n = 2 })
						S.hit(u, P, 6, 9 * k, { knock = 6, up = 14, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.6, function()
						S.say(P + UP * 4, "SCIOLTO!", cG, 0.5)
						for s = 1, 2 do
							for j = 1, NS do
								S.fade(segs[s][j], 0.4)
							end
							S.fade(tails[s], 0.4)
							S.fade(tips[s], 0.4)
						end
						S.fade(knot, 0.4)
					end },
				})
			end, "lacci_scarpe fiocco")
		end,
	}
end
