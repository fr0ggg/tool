-- PARCHEGGIO MULTIPIANO (stella Q, build): la torre di cemento dove sali e domini l'arena resta. In piu'
-- accanto al nemico si accende l'insegna verde "P LIBERO" e sotto i suoi piedi il parcheggio si costruisce
-- da solo, un piano alla volta: "PIANO 1!", "PIANO 2!", "PIANO 3!", e lui sale a scossoni in cima alla pila
-- (il cerchio e' l'avviso). Poi l'insegna diventa rossa: "COMPLETO!"... e i piani si richiudono uno
-- sull'altro come una fisarmonica di cemento: "PATAPUM!". Resta solo una nuvola di polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CONCRETE = Color3.fromRGB(170, 170, 165)
	local GREY = Color3.fromRGB(110, 110, 115)
	local GREEN = Color3.fromRGB(60, 210, 90)
	local RED = Color3.fromRGB(230, 50, 50)
	local LINE = Color3.fromRGB(250, 220, 60)
	local N = 3
	local H = 2.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CONCRETE
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, LINE)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local s = Vector3.new(-d.Z, 0, d.X)
				-- il parcheggio e' una colonna: conta anche chi sta piu' in alto sopra la pila (fino a 20)
				local function col()
					local y = P.Y
					if e and e.alive then
						y = math.clamp(G.pos(e).Y - 3, P.Y, P.Y + 20)
					end
					return Vector3.new(P.X, y, P.Z)
				end
				local L = 3.4
				local slabs, lines, pillars = {}, {}, {}
				for i = 1, N do
					slabs[i] = S.part({ size = Vector3.new(7, 0.8, 7), color = cC, mat = "Concrete", transp = 1, life = L })
					lines[i] = S.part({ size = Vector3.new(0.3, 0.05, 5), color = c, neon = true, transp = 1, life = L })
				end
				for i = 1, 4 do
					pillars[i] = S.part({ size = Vector3.new(0.8, 1, 0.8), color = cG, mat = "Concrete", life = L })
				end
				local SP = P + s * 6
				local post = S.part({ size = Vector3.new(0.4, 5, 0.4), color = cG, mat = "Metal", cf = S.face(SP + UP * 2.5, d), life = L })
				local panel = S.part({ size = Vector3.new(2.6, 2.6, 0.4), color = GREEN, neon = true, cf = S.face(SP + UP * 5.6, -d), life = L })
				-- lv: quanti piani ci sono (anche frazioni mentre salgono); squash: quanto e' schiacciata la pila
				local st = { lv = 0, squash = 1, stop = false }
				S.loop(function(dt, t)
					if st.stop or not slabs[1].Parent then
						return false
					end
					local top = 0
					for i = 1, N do
						local f = math.clamp(st.lv - (i - 1), 0, 1)
						local y = (st.lv - i) * H * st.squash
						local yy = math.max(0, y) + 0.4
						slabs[i].Transparency = (f > 0) and 0 or 1
						lines[i].Transparency = (f > 0) and 0 or 1
						slabs[i].CFrame = S.face(P + UP * yy, d)
						lines[i].CFrame = S.face(P + UP * (yy + 0.42), d)
						if f > 0 then
							top = math.max(top, yy)
						end
					end
					local ph = math.max(0.2, top)
					for i = 1, 4 do
						local a = (i - 0.5) * math.pi / 2
						local q = P + (d * math.cos(a) + s * math.sin(a)) * 4.4
						pillars[i].Size = Vector3.new(0.8, ph, 0.8)
						pillars[i].CFrame = S.face(q + UP * (ph / 2), d)
					end
					return S.alive(rec)
				end, L)
				S.say(panel, "P LIBERO", GREEN, 0.8)
				S.warn(P, 4, 0.7, c)
				local function floor(at, n)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.lv
						S.anim(0.15, function(a)
							st.lv = from + (n - from) * S.ease.out(a)
						end)
						S.show("label", P + UP * (5 + n * H), { tx = "PIANO " .. n .. "!", c = c, size = 0.8 + n * 0.1 })
						S.hit(u, col(), 4, 2 * k, { knock = 0, up = 13 + n * 3, fx = item.fx, bag = rec })
					end, "multipiano piano")
				end
				floor(0.7, 1)
				floor(1.05, 2)
				floor(1.4, 3)
				S.seq({
					{ 0.7, function()
						S.warn(P, 4, 1, c)
					end },
					{ 1.6, function()
						panel.Color = RED
						S.say(panel, "COMPLETO!", RED, 0.9)
						S.warn(P, 5, 0.7, RED)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.squash = 1 - 0.85 * a
						end)
						S.show("label", P + UP * 6, { tx = "PATAPUM!", c = cC, size = 1.4 })
						S.fx("quake", { pos = P, r = 6 })
						S.show("smoke", P + UP, { c = cC, n = 8 })
						S.hit(u, col(), 5, 8 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						st.stop = true
						for i = 1, N do
							S.fade(slabs[i], 0.35)
							S.fade(lines[i], 0.35)
						end
						for i = 1, 4 do
							S.fade(pillars[i], 0.35)
						end
						S.fade(post, 0.35)
						S.fade(panel, 0.35)
					end },
				})
			end, "parcheggio_multipiano")
		end,
	}
end
