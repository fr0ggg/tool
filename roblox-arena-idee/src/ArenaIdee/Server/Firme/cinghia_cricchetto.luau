-- CINGHIA A CRICCHETTO (stella Q, throw): la cinghia che aggancia e tira resta. In piu' ai due lati del
-- nemico piombano due GANCI che si piantano per terra, "TAC! TAC!", e sopra di lui si tende un arco di cinghia
-- arancione (il cerchio e' l'avviso). Il cricchetto si mette al lavoro: "CRIC!" "CRIC!" "CRIC!", a ogni scatto
-- la cinghia scende e lo stringe: "LEGATO COME UN PACCO!". Poi "TROPPO STRETTO..." trema tutta, finche' la
-- levetta salta, "CLAC!", e la cinghia scatta in alto come una fionda: "TWANG!", lui vola su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(245, 130, 30)
	local STEEL = Color3.fromRGB(150, 155, 165)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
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
				local k = S.mul(item)
				local cO = item.colors[1] or ORANGE
				local cS = item.colors[2] or STEEL
				local c = G.fxColor(item.fx, cO)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P + side * 3.6
				local B = P - side * 3.6
				local L = 3.9
				local hook1 = S.part({ size = Vector3.new(0.8, 1.6, 0.8), color = cS, mat = "Metal", life = L })
				local hook2 = S.part({ size = Vector3.new(0.8, 1.6, 0.8), color = cS, mat = "Metal", life = L })
				local seg = {}
				for i = 1, 3 do
					seg[i] = S.part({ size = Vector3.new(1, 0.25, 1.4), color = cO, transp = 1, life = L })
				end
				local box = S.part({ size = Vector3.new(1.4, 1, 1.8), color = cS, mat = "Metal", life = L })
				local lever = S.part({ size = Vector3.new(0.3, 0.3, 2), color = Color3.fromRGB(60, 60, 70), mat = "Metal", life = L })
				-- st.h: altezza dell'arco; st.hy: ganci (cadono dall'alto); st.lev: angolo della levetta; st.amp: tremolio
				local st = { h = 7.5, hy = 14, lev = 0, amp = 0, on = false }
				local function strap(a, b, s)
					local len = (b - a).Magnitude
					if len < 0.05 then
						return
					end
					s.Size = Vector3.new(1.4, 0.25, len)
					s.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					local h1 = A + UP * (0.8 + st.hy)
					local h2 = B + UP * (0.8 + st.hy)
					hook1.CFrame = CFrame.new(h1)
					hook2.CFrame = CFrame.new(h2)
					if st.on then
						local h = st.h + math.sin(t * 60) * st.amp
						local tA = P + side * 1.3 + UP * h
						local tB = P - side * 1.3 + UP * h
						strap(h1, tA, seg[1])
						strap(tA, tB, seg[2])
						strap(tB, h2, seg[3])
						local m = h1:Lerp(tA, 0.5)
						local cf = CFrame.lookAt(m, tA)
						box.CFrame = cf * CFrame.new(0, 0.5, 0)
						lever.CFrame = cf * CFrame.new(0, 1, 0) * CFrame.Angles(st.lev, 0, 0) * CFrame.new(0, 0, -0.9)
					else
						box.CFrame = CFrame.new(h1 + UP * 1.5)
						lever.CFrame = CFrame.new(h1 + UP * 2.2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.hy = 14 * (1 - a)
				end, function()
					st.on = true
					for i = 1, 3 do
						seg[i].Transparency = 0
					end
					S.show("label", P + UP * 6, { tx = "TAC! TAC!", c = cS, size = 0.9 })
					S.fx("thud", { pos = A, r = 1.5 })
					S.fx("thud", { pos = B, r = 1.5 })
				end)
				S.warn(P, 3.2, 1.0, c)
				local function cric(i, h)
					st.lev = -0.9
					S.anim(0.18, function(a)
						st.lev = -0.9 * (1 - a)
					end)
					local from = st.h
					S.anim(0.2, function(a)
						st.h = from + (h - from) * S.ease.out(a)
					end)
					S.show("label", A + UP * 4, { tx = "CRIC!", c = cO, size = 0.7 + i * 0.1 })
				end
				S.seq({
					{ 0.9, function()
						cric(1, 5)
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.warn(P, 3.2, 0.6, c)
					end },
					{ 1.3, function()
						cric(2, 3.6)
					end },
					{ 1.7, function()
						cric(3, 2.6)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 7, "LEGATO COME UN PACCO!", cO, 0.6)
						local n, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1)
						end
					end },
					{ 2.1, function()
						S.say(box, "TROPPO STRETTO...", cS, 0.6)
						S.warn(P, 3.8, 0.65, c)
						S.anim(0.6, function(a)
							st.amp = 0.35 * a
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.amp = 0
						st.lev = 1.3
						S.show("label", A + UP * 5, { tx = "CLAC!", c = cS, size = 0.9 })
						S.show("label", P + UP * 8, { tx = "TWANG!", c = c, size = 1.4 })
						S.anim(0.25, function(a)
							st.h = 2.6 + 11 * S.ease.back(a)
						end)
						S.fx("jump", { c = cO, pos = P })
						S.hit(u, P, 3.8, 8 * k, { knock = 6, up = 12, fx = item.fx, bag = rec })
					end },
					{ 3.3, function()
						for _, p in ipairs({ hook1, hook2, seg[1], seg[2], seg[3], box, lever }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "cinghia_cricchetto")
		end,
	}
end
