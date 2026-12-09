-- LEASH (stella T, throw): lanci la tavola da surf e il laccio te la riporta alla caviglia, come sempre. In
-- piu' una seconda tavola vola oltre il nemico e il suo laccio gli si chiude attorno alla caviglia con lo
-- strappo del velcro: "SCRATCH!". La tavola parte da sola su una scia di schiuma e lui le va dietro come uno
-- sciatore d'acqua, "SCI NAUTICO!", con due strattoni in curva (il cerchio e' l'avviso). Alla fine il velcro
-- si apre, "STRAPP!", lui vola via e la tavola torna da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TURQ = Color3.fromRGB(40, 200, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local CORD = Color3.fromRGB(30, 30, 40)
	local NC = 4

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, UP)
	end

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cT = item.colors[1] or TURQ
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, cT)
				local L = 3.6
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local board = S.part({ size = Vector3.new(1.6, 0.3, 5), color = cT, life = L })
				local strip = S.part({ size = Vector3.new(0.35, 0.32, 5.05), color = cW, life = L })
				local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.3, 1.3), color = CORD, transp = 1, life = L })
				local cord = {}
				for i = 1, NC do
					cord[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = CORD, transp = 1, life = L })
				end
				-- st.bp = posizione della tavola, st.tied = laccio chiuso, st.home = rientro
				local st = { bp = G.pos(u) + UP * 2, face = d, tied = false }
				S.loop(function(dt, t)
					if not board.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.bp, st.bp + st.face) * CFrame.Angles(0, 0, math.sin(t * 8) * 0.15)
					board.CFrame = cf
					strip.CFrame = cf
					if st.tied and e.alive then
						local ank = G.pos(e) - UP * 2.2
						cuff.Transparency = 0
						cuff.CFrame = CFrame.new(ank) * CFrame.Angles(0, 0, math.pi / 2)
						local tail = st.bp - st.face * 2.5
						local prev = ank
						for i = 1, NC do
							local a = i / NC
							local q = ank:Lerp(tail, a) + UP * math.sin(a * math.pi) * 0.8 * math.abs(math.sin(t * 6))
							cord[i].Transparency = 0
							rod(cord[i], prev, q, 0.15)
							prev = q
						end
					end
					return S.alive(rec)
				end, L)
				local B = P + d * 6
				S.anim(0.5, function(a)
					st.bp = (G.pos(u) + UP * 2):Lerp(B + UP * 0.4, a) + UP * (6 * 4 * a * (1 - a))
				end)
				S.warn(P, 3.5, 0.9, c)
				local function tug(at, to, dmg, txt, opts)
					local ep = nil
					G.after(at - 0.6, function()
						if S.alive(rec) and u.alive and e.alive then
							ep = S.ground(G.pos(e))
							S.warn(ep, 3.5, 0.6, c)
						end
					end, "leash avviso")
					G.after(at, function()
						if not (S.alive(rec) and u.alive and ep) then
							return
						end
						local pull = G.flatDir(ep, to)
						if pull.Magnitude < 0.1 then
							pull = d
						end
						S.show("label", ep + UP * 5, { tx = txt, c = cT, size = 1 })
						S.show("props", ep, { mode = "ball", c = cW, n = 5, size = 0.4 })
						opts.bag = rec
						opts.fx = item.fx
						S.hit(u, ep - pull * 2.5, 3.6, dmg, opts)
					end, "leash strattone")
				end
				local W1 = B + side * 7
				local W2 = B - side * 7 + d * 3
				S.seq({
					{ 0.55, function()
						st.tied = true
						S.show("label", P + UP * 5, { tx = "SCRATCH!", c = cW, size = 1 })
					end },
					{ 0.75, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
							S.say(P + UP * 6, "SCI NAUTICO!", cT, 0.8)
						end
						local A0 = st.bp
						S.anim(0.6, function(a)
							st.bp = A0:Lerp(W1 + UP * 0.4, S.ease.inOut(a))
							st.face = G.flatDir(A0, W1)
						end)
					end },
					{ 1.4, function()
						local A1 = st.bp
						S.anim(0.7, function(a)
							st.bp = A1:Lerp(W2 + UP * 0.4, S.ease.inOut(a))
							st.face = G.flatDir(A1, W2)
						end)
					end },
				})
				tug(1.35, W1, 4 * k, "STRATTONE!", { knock = 26, up = 6 })
				tug(2.1, W2, 4 * k, "CURVA!", { knock = 26, up = 6 })
				tug(2.75, W2 + d * 6, 9 * k, "STRAPP!", { knock = 38, up = 14 })
				G.after(2.8, function()
					st.tied = false
					S.fade(cuff, 0.2)
					for i = 1, NC do
						S.fade(cord[i], 0.2)
					end
					if not u.alive then
						S.fade(board, 0.3)
						S.fade(strip, 0.3)
						return
					end
					local A2 = st.bp
					S.anim(0.5, function(a)
						local home = u.alive and G.pos(u) or A2
						st.bp = A2:Lerp(home + UP * 1, a) + UP * (5 * 4 * a * (1 - a))
						st.face = G.flatDir(A2, home)
						if st.face.Magnitude < 0.1 then
							st.face = d
						end
					end, function()
						S.say(board, "A CASA!", cT, 0.5)
						S.fade(board, 0.3)
						S.fade(strip, 0.3)
					end)
				end, "leash ritorno")
			end, "leash")
		end,
	}
end
