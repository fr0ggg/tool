-- PALMA DA DATTERI (stella T, uproot): strappi la palma e la scagli, come sempre. In piu' accanto al nemico
-- spunta una seconda palma da datteri, storta come quelle dell'oasi, che si allunga fino a stargli sopra:
-- "UN PO' D'OMBRA?". Le foglie si chiudono all'ingiu' attorno a lui come un ombrello rovesciato (il cerchio
-- avvisa): "CHE FRESCO...", e lui resta li' rallentato sotto la tenda verde. Le foglie si tendono, tremano...
-- e "SCIUFF!" si riaprono di scatto come una molla: il nemico e i datteri volano via tutt'attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(140, 100, 60)
	local BARK2 = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(80, 150, 60)
	local DATE = Color3.fromRGB(170, 90, 35)
	local NF = 7
	local NT = 4
	local FL = 7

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
			local cL = item.colors[1] or LEAF
			local cB = item.colors[2] or BARK
			local c = G.fxColor(item.fx, cL)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P + side * 4)
				local T = P + side * 0.6 + UP * 8.5
				local L = 3.5
				local trunk, fronds, dates = {}, {}, {}
				for i = 1, NT do
					trunk[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.2, 1.2), color = (i % 2 == 0) and BARK2 or cB, mat = "Wood", life = L })
				end
				for i = 1, NF do
					fronds[i] = S.part({ size = Vector3.new(1.5, 0.15, FL), color = cL, mat = "Grass", life = L })
				end
				for i = 1, 4 do
					dates[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.1, 0.9), color = DATE, life = L })
				end
				-- g = crescita, el = angolo delle foglie (positivo aperte, negativo chiuse), tr = tremito, free = datteri in volo
				local st = { g = 0, el = 0.35, tr = 0, free = false }
				S.loop(function(dt, t)
					if not trunk[1].Parent then
						return false
					end
					local top = B:Lerp(T, st.g)
					local v = top - B
					local len = math.max(0.2, v.Magnitude)
					for i = 1, NT do
						local a0 = (i - 1) / NT
						local mid = B + v * (a0 + 0.5 / NT)
						trunk[i].Size = Vector3.new(len / NT + 0.05, 1.2 - i * 0.08, 1.2 - i * 0.08)
						trunk[i].CFrame = CFrame.lookAt(mid, mid + v) * CFrame.Angles(0, math.pi / 2, 0)
					end
					local fl = FL * st.g
					for i = 1, NF do
						local an = (i - 1) * math.pi * 2 / NF
						local h = Vector3.new(math.cos(an), 0, math.sin(an))
						local el = st.el + math.sin(t * 50 + i) * st.tr
						local fd = h * math.cos(el) + UP * math.sin(el)
						fronds[i].Size = Vector3.new(1.5, 0.15, math.max(0.2, fl))
						fronds[i].CFrame = CFrame.lookAt(top, top + fd) * CFrame.new(0, 0, -fl / 2)
					end
					if not st.free then
						for i = 1, 4 do
							local an = i * math.pi / 2
							dates[i].CFrame = CFrame.new(top + Vector3.new(math.cos(an), 0, math.sin(an)) * 0.7 - UP * 0.8)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.g = S.ease.back(a)
				end)
				S.fx("uproot", { pos = B, r = 2 })
				S.say(T + UP * 3, "UN PO' D'OMBRA?", cL, 0.7)
				S.seq({
					{ 0.45, function()
						S.warn(P, 4.2, 0.8, c)
						S.anim(0.75, function(a)
							st.el = 0.35 - 1.55 * S.ease.inOut(a)
						end)
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 5, "CHE FRESCO...", cL, 0.6)
						S.hit(u, P, 4.2, 4 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						st.tr = 0.06
						S.warn(P, 7, 0.65, c)
						S.show("label", P + UP * 7, { tx = "...", c = cL, size = 0.8 })
					end },
					{ 2.05, function()
						st.tr = 0
						S.anim(0.3, function(a)
							st.el = -1.2 + 1.8 * S.ease.elastic(a)
						end)
						st.free = true
						for i = 1, 4 do
							local an = i * math.pi / 2 + 0.4
							local dp = dates[i]
							S.fly(dp, dp.Position, S.ground(P + Vector3.new(math.cos(an), 0, math.sin(an)) * 9) + UP * 0.5, 0.6, 4, nil, 1)
							S.fade(dp, 0.7)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 2, { tx = "SCIUFF!", c = cL, size = 1.3 })
						S.show("props", P + UP * 2, { c = DATE, c2 = cL, n = 10, mode = "ball" })
						S.hit(u, P + side * 0.6, 7, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.anim(0.45, function(a)
							st.g = 1 - a
						end)
					end },
					{ 3.2, function()
						for i = 1, NF do
							S.fade(fronds[i], 0.2)
						end
						for i = 1, NT do
							S.fade(trunk[i], 0.2)
						end
					end },
				})
			end, "palma_da_datteri")
		end,
	}
end
