-- MARCIAPIEDE (stella K, colpo): l'onda di lastre che travolge resta. In piu' sotto il nemico si accende un
-- MARCIAPIEDE MOBILE con le righe gialle ai bordi (l'avviso) e le lastre cominciano a scorrere "TAC TAC TAC",
-- trascinandolo verso un cordolo che spunta alla fine: "ATTENTO AL GRADINO!". Il nastro accelera, "PIU'
-- VELOCE!", lui ci arriva coi piedi che corrono a vuoto, inciampa nel gradino e ruzzola: "INCIAMPATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 155)
	local DARK = Color3.fromRGB(70, 70, 75)
	local YEL = Color3.fromRGB(255, 210, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or GREY
			local c = G.fxColor(item.fx, YEL)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P - d * 5
				local LEN, W = 11, 4.2
				local C = A + d * (LEN / 2)
				local L = 3.4
				-- st.off = scorrimento lastre, st.fast = velocita' del nastro, st.curb = altezza del gradino
				local st = { off = 0, curb = -1.2, fast = 1 }
				local E = A + d * (LEN - 2)
				local base = S.part({ size = Vector3.new(W, 0.3, LEN), color = DARK, mat = "Concrete", life = L })
				local edges = {}
				for i = 1, 2 do
					edges[i] = S.part({ size = Vector3.new(0.35, 0.34, LEN), color = YEL, neon = true, life = L })
				end
				local slabs = {}
				for i = 1, 4 do
					slabs[i] = S.part({ size = Vector3.new(W - 1, 0.36, 2.2), color = cS, mat = "Concrete", life = L })
				end
				local curb = S.part({ size = Vector3.new(W, 1.4, 0.9), color = cS, mat = "Concrete", life = L })
				S.loop(function(dt)
					if not base.Parent then
						return false
					end
					st.off = (st.off + 6 * st.fast * (dt or 0.03)) % (LEN / 4)
					local hinge = S.face(A + UP * 0.2, d)
					base.CFrame = hinge * CFrame.new(0, 0, -LEN / 2)
					edges[1].CFrame = hinge * CFrame.new(W / 2, 0, -LEN / 2)
					edges[2].CFrame = hinge * CFrame.new(-W / 2, 0, -LEN / 2)
					for i = 1, 4 do
						local z = ((i - 1) * LEN / 4 + st.off) % LEN
						slabs[i].CFrame = hinge * CFrame.new(0, 0.05, -z - 0.2)
					end
					curb.CFrame = hinge * CFrame.new(0, st.curb, -LEN + 0.45)
					return S.alive(rec)
				end, L)
				S.warn(C, 5.5, 1.0, c)
				S.show("label", C + UP * 4, { tx = "TAC TAC TAC", c = cS, size = 0.8 })
				-- il nastro trascina verso il cordolo
				S.loop(function(dt, t)
					if not (S.alive(rec) and u.alive) then
						return false
					end
					local list = S.targets(u.team, C, 6)
					for i = 1, #list do
						local t2 = list[i].u
						if G.segDist(G.pos(t2), A, A + d * LEN) <= W / 2 + 1 and (G.pos(t2) - A):Dot(d) < LEN - 1.5 then
							G.pull(t2, d * 7 * st.fast * (dt or 0.03))
						end
					end
					return t < 1.5
				end, 1.6)
				S.seq({
					{ 0.6, function()
						S.anim(0.25, function(a)
							st.curb = -1.2 + 2 * S.ease.back(a)
						end)
						S.say(curb, "ATTENTO AL GRADINO!", YEL, 0.9)
					end },
					{ 1.0, function()
						st.fast = 3
						-- il punto della caduta si fissa qui: dove sta lui ora (se e' ancora sul nastro) o il gradino
						if e and e.alive and (S.ground(G.pos(e)) - E).Magnitude < 12 then
							E = S.ground(G.pos(e)):Lerp(E, 0.5)
						end
						S.say(C + UP * 4, "PIU' VELOCE!", c, 0.6)
						S.warn(E, 5, 0.6, c)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.fast = 1
						S.show("label", E + UP * 6, { tx = "INCIAMPATO!", c = cS, size = 1.3 })
						S.fx("thud", { pos = E, r = 4 })
						S.shake(E, 0.4)
						local _, list = S.hit(u, E, 5, 9 * k, { knock = 24, up = 6, stun = 0.9, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.show("glyphs", list[i].u, { tx = "*", c = YEL, n = 5, mode = "orbit" })
						end
						S.anim(0.3, function(a)
							st.curb = 0.8 - 2 * a
						end)
					end },
					{ 2.6, function()
						S.fade(base, 0.5)
						S.fade(edges[1], 0.5)
						S.fade(edges[2], 0.5)
						S.fade(curb, 0.5)
						for i = 1, 4 do
							S.fade(slabs[i], 0.5)
						end
					end },
				})
			end, "marciapiede")
		end,
	}
end
