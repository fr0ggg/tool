-- BOUGANVILLE (stella S, build): i rami fioriti e spinosi che chiudono il nemico in gabbia restano. In piu'
-- accanto a lui la bouganville cresce alta e si piega sopra la sua testa come una fontana, e dalla chioma
-- comincia a scendere una CASCATA di brattee leggere come carta velina, fucsia, arancio e bianche:
-- "FRUSH... FRUSH...". Per terra il mucchio di carta cresce, gli arriva alle ginocchia e lo rallenta (il
-- cerchio avvisa). Quando e' troppo alto, "TROPPA CARTA...", il mucchio esplode come una fontana di
-- coriandoli: "FRUSHHH!", e lo lancia per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(225, 40, 150)
	local ORANGE = Color3.fromRGB(255, 140, 60)
	local WHITE = Color3.fromRGB(250, 240, 245)
	local LEAF = Color3.fromRGB(70, 130, 60)
	local NB = 14
	local NS = 4

	local function rod(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cF = item.colors[1] or FUCHSIA
				local cL = item.colors[2] or LEAF
				local c = G.fxColor(item.fx, cF)
				local cols = { cF, ORANGE, WHITE }
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 5
				local L = 3.8
				local st = { grow = 0, pour = 0, heap = 0, on = true }
				local segs = {}
				for i = 1, NS do
					segs[i] = S.part({ size = Vector3.new(0.5, 0.5, 1), color = Color3.fromRGB(120, 90, 60), mat = "Wood", life = L })
				end
				local crown = S.part({ shape = "Ball", size = Vector3.new(4.4, 2.2, 4.4), color = cF, mat = "Fabric", life = L })
				local leaves = S.part({ shape = "Ball", size = Vector3.new(3.6, 1.6, 3.6), color = cL, mat = "Grass", life = L })
				local heap = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cF, mat = "Fabric", transp = 1, life = L })
				local bits = {}
				for i = 1, NB do
					bits[i] = { p = S.part({ size = Vector3.new(0.9, 0.06, 0.8), color = cols[i % 3 + 1], transp = 1, life = L }), ph = i / NB, r = math.random() * 1.6, a = math.random() * 6.28 }
				end
				local function curve(a)
					-- dal piede della pianta su in alto e poi giu' sopra il nemico, come una fontana
					local x = 1 - a
					local h = 9 * math.sin(math.min(1, a * 1.25) * math.pi * 0.5) - 1.5 * math.max(0, a - 0.8) * 5
					return P + side * (5 * x) + UP * h
				end
				S.loop(function(dt, t)
					if not (st.on and crown.Parent) then
						return false
					end
					local g = st.grow
					local prev = B
					for i = 1, NS do
						local q = curve(i / NS * g)
						q = B:Lerp(q, g)
						rod(segs[i], prev, q + Vector3.new(0.01, 0, 0.01), 0.5)
						prev = q
					end
					crown.CFrame = CFrame.new(prev + UP * 0.6) * CFrame.Angles(0, t * 0.3, 0)
					leaves.CFrame = CFrame.new(prev + UP * 0.2)
					local top = prev
					for i = 1, NB do
						local b = bits[i]
						local f = (t * 0.9 + b.ph) % 1
						if st.pour > 0 then
							b.p.Transparency = 0
							local y = (top.Y - 0.5) - (top.Y - 0.5 - P.Y - st.heap * 1.4) * f
							local o = Vector3.new(math.cos(b.a + t * 2), 0, math.sin(b.a + t * 2)) * (b.r + math.sin(f * 9) * 0.4)
							b.p.CFrame = CFrame.new(Vector3.new(P.X, y, P.Z) + o) * CFrame.Angles(f * 7 + i, f * 5, f * 6)
						else
							b.p.Transparency = 1
						end
					end
					local hs = st.heap
					heap.Transparency = hs > 0.02 and 0 or 1
					heap.Size = Vector3.new(1 + 5.5 * hs, 0.3 + 2.8 * hs, 1 + 5.5 * hs)
					heap.CFrame = CFrame.new(P + UP * (0.1 + 0.6 * hs))
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.grow = S.ease.back(a)
				end)
				S.seq({
					{ 0.5, function()
						st.pour = 1
						S.say(P + UP * 9.5, "FRUSH... FRUSH...", cF, 0.9)
						S.warn(P, 3.2, 0.6, c)
						S.anim(1.6, function(a)
							st.heap = a
						end)
					end },
					{ 1.1, function()
						if u.alive then
							S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						end
					end },
					{ 1.6, function()
						if u.alive then
							S.hit(u, P, 3.4, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						end
					end },
					{ 1.8, function()
						S.say(P + UP * 6, "TROPPA CARTA...", ORANGE, 0.7)
						S.warn(P, 3.8, 0.7, c)
					end },
					{ 2.5, function()
						st.pour = 0
						st.heap = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "FRUSHHH!", c = cF, size = 1.4 })
						S.show("confetti", P + UP * 2, { c = cF, c2 = ORANGE, n = 26 })
						S.show("props", P + UP, { c = WHITE, n = 8, mode = "wedge" })
						S.hit(u, P, 3.8, 8 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						st.on = false
						S.fade(crown, 0.4)
						S.fade(leaves, 0.4)
						for i = 1, NS do
							S.fade(segs[i], 0.4)
						end
						for i = 1, NB do
							S.remove(bits[i].p, 0)
						end
						S.remove(heap, 0)
					end },
				})
			end, "bouganville")
		end,
	}
end
