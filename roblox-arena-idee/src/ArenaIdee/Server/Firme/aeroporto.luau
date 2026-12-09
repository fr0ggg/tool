-- AEROPORTO (stella R, build): il mini aeroporto che lancia aerei-razzo resta. In piu' dal terminal esce il
-- CORRIDOIO D'IMBARCO, quello coperto che si attacca agli aerei: si allunga verso il nemico un pezzo alla volta,
-- "CLUNK! CLUNK!", con la striscia per terra come avviso. In fondo la bocca a soffietto si gonfia e lo
-- "aggancia" di colpo, "SBLONF!", sbalzandolo via: "IMBARCO COMPLETATO!". Poi il corridoio si ritira.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(235, 238, 242)
	local GREY = Color3.fromRGB(130, 135, 145)
	local GLASS = Color3.fromRGB(120, 190, 235)
	local RUBBER = Color3.fromRGB(40, 40, 45)
	local NSEG = 4
	local Y = 4.5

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
				local cW = item.colors[2] or WHITE
				local cG = item.colors[3] or GREY
				local cV = item.colors[1] or GLASS
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- il terminal sta accanto a te; il corridoio arriva fino al nemico
				local A = S.ground(G.pos(u) + side * 4)
				local dd = G.flatDir(A, P)
				local len = math.clamp((Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude - 1.5, 8, 34)
				local L = 3.6
				local rot = S.part({ shape = "Cylinder", size = Vector3.new(Y + 2.5, 5, 5), color = cG, mat = "Metal", life = L })
				local segs, wins = {}, {}
				for i = 1, NSEG do
					local s = 1 - (i - 1) * 0.06
					segs[i] = S.part({ size = Vector3.new(4.4 * s, 4 * s, 1), color = cW, life = L })
					wins[i] = S.part({ size = Vector3.new(4.5 * s, 1, 1), color = cV, mat = "Glass", transp = 0.3, life = L })
				end
				local leg = S.part({ shape = "Cylinder", size = Vector3.new(Y, 0.7, 0.7), color = cG, mat = "Metal", life = L })
				local bel = {}
				for i = 1, 3 do
					bel[i] = S.part({ size = Vector3.new(4.6, 4.2, 0.35), color = RUBBER, mat = "Fabric", life = L })
				end
				local strip = S.part({ size = Vector3.new(3, 0.1, len), color = c, neon = true, transp = 0.6, life = 1.8, cf = CFrame.lookAt(A + dd * (len / 2) + UP * 0.1, A + dd * len + UP * 0.1) })
				-- st.ext: quanto e' allungato (0..1); st.puff: soffietto gonfio; st.rise: esce da terra
				local st = { ext = 0, puff = 0, rise = 0 }
				S.loop(function()
					if not rot.Parent then
						return false
					end
					local yy = Y * st.rise
					rot.CFrame = CFrame.new(A + UP * (yy + 1.25 - Y * 0.5 + 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
					local reach = 2 + (len - 2) * st.ext
					for i = 1, NSEG do
						local a0 = reach * (i - 1) / NSEG
						local a1 = reach * i / NSEG + 0.6
						local mid = A + dd * ((a0 + a1) / 2) + UP * yy
						local sz = segs[i].Size
						segs[i].Size = Vector3.new(sz.X, sz.Y, math.max(1, a1 - a0))
						segs[i].CFrame = S.face(mid, dd)
						wins[i].Size = Vector3.new(wins[i].Size.X, 1, math.max(1, a1 - a0 - 0.4))
						wins[i].CFrame = S.face(mid + UP * 0.6, dd)
					end
					local tip = A + dd * reach + UP * yy
					leg.CFrame = CFrame.new(tip - dd * 1.5 + UP * (-yy * 0.5 - 1)) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 3 do
						local g = 1 + st.puff * 0.35 * (4 - i) / 3
						bel[i].Size = Vector3.new(4.6 * g, 4.2 * g, 0.35)
						bel[i].CFrame = S.face(tip + dd * (0.3 + (i - 1) * (0.45 + st.puff * 0.5)), dd)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("bubble", A + UP * (Y + 5), { tx = "CORRIDOIO D'IMBARCO IN ARRIVO!", c = cW })
				S.warn(P, 4.5, 1.25, c)
				S.seq({
					{ 0.3, function()
						S.anim(0.9, function(a)
							st.ext = S.ease.out(a)
						end)
					end },
					{ 0.45, function()
						S.show("label", A + dd * (len * 0.3) + UP * (Y + 4), { tx = "CLUNK!", c = cG, size = 0.7 })
					end },
					{ 0.85, function()
						S.show("label", A + dd * (len * 0.7) + UP * (Y + 4), { tx = "CLUNK!", c = cG, size = 0.8 })
					end },
					{ 1.15, function()
						S.anim(0.3, function(a)
							st.puff = S.ease.out(a)
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.puff = 1 + a * 0.6
						end)
						S.show("label", P + UP * 7, { tx = "SBLONF!", c = c, size = 1.3 })
						S.show("ring", P + UP * 2, { c = c, r = 6 })
						S.shake(P, 0.4)
						S.hit(u, P, 4.5, 12 * k, { knock = 42, up = 9, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 1.9, function()
						S.show("bubble", P + UP * 6, { tx = "IMBARCO COMPLETATO!", c = cV })
					end },
					{ 2.3, function()
						S.anim(0.7, function(a)
							st.ext = 1 - S.ease.inOut(a)
							st.puff = 1.6 * (1 - a)
						end)
					end },
					{ 3.05, function()
						S.fade(rot, 0.4)
						S.fade(leg, 0.4)
						for i = 1, NSEG do
							S.fade(segs[i], 0.4)
							S.fade(wins[i], 0.4)
						end
						for i = 1, 3 do
							S.fade(bel[i], 0.4)
						end
					end },
				})
			end, "aeroporto")
		end,
	}
end
