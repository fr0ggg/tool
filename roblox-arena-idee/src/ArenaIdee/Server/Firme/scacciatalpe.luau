-- SCACCIATALPE (stella N, build): il picchetto che fa bzzz resta piantato come sempre. In piu' le onde del
-- ronzio corrono sotto terra fino al nemico (cerchio d'avviso) e svegliano una TALPA che dormiva proprio
-- li' sotto: salta fuori tappandosi le orecchie, "CHE RUMORE!", e la zolla lancia in aria il nemico. Poi
-- la talpa scappa via scavando di gran fretta e dietro di lei saltano su tre mucchietti di terra, PUF PUF
-- PUF, uno dopo l'altro. All'ultimo rispunta il nasino: "QUI NON TORNO PIU'!". (La talpa non si fa niente.)
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(75, 65, 70)
	local PINK = Color3.fromRGB(255, 160, 175)
	local DIRT = Color3.fromRGB(115, 80, 50)
	local BUZZ = Color3.fromRGB(200, 170, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(60, 150, 70)
			local c = G.fxColor(item.fx, BUZZ)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local A = O + d * 3 + Vector3.new(-d.Z, 0, d.X) * 2.5
				local L = 3.8
				local stake = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.5, 0.5), color = cS, life = L, cf = CFrame.new(A + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2) })
				S.loop(function(dt, t)
					if not stake.Parent then
						return false
					end
					stake.CFrame = CFrame.new(A + UP * 1.5 + Vector3.new(math.sin(t * 70) * 0.12, 0, math.cos(t * 63) * 0.12)) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.say(stake, "BZZZ BZZZ!", c, 0.8)
				for i = 1, 3 do
					G.after(0.1 + (i - 1) * 0.25, function()
						S.show("ring", A:Lerp(P, i / 3) + UP * 0.3, { c = c, n = 1, r = 3 })
					end, "scacciatalpe onda")
				end
				S.warn(P, 3.5, 0.9, c)
				local hump = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DIRT, mat = "Ground", life = 1.3, cf = CFrame.new(P) })
				S.anim(0.85, function(a)
					if hump.Parent then
						local r = 1 + a * 3 + math.sin(a * 40) * 0.2
						hump.Size = Vector3.new(r, r * 0.5, r)
					end
				end)
				local mole = S.part({ shape = "Ball", size = Vector3.new(2.2, 2, 2.4), color = FUR, mat = "Fabric", life = L, transp = 1 })
				local nose = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.5, 0.6), color = PINK, life = L, transp = 1 })
				local pawL = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.3, 0.8), color = PINK, life = L, transp = 1 })
				local pawR = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.3, 0.8), color = PINK, life = L, transp = 1 })
				local side = Vector3.new(-d.Z, 0, d.X)
				local function place(p, ears)
					if not mole.Parent then
						return
					end
					local cf = CFrame.lookAt(p, p - d)
					mole.CFrame = cf
					nose.CFrame = cf * CFrame.new(0, 0, -1.2)
					local hy = ears and 0.6 or -0.3
					pawL.CFrame = cf * CFrame.new(-1, hy, -0.4) * CFrame.Angles(0, 0, ears and 1.3 or 0)
					pawR.CFrame = cf * CFrame.new(1, hy, -0.4) * CFrame.Angles(0, 0, ears and -1.3 or 0)
				end
				local function show(on)
					for _, p in ipairs({ mole, nose, pawL, pawR }) do
						p.Transparency = on and 0 or 1
					end
				end
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(hump)
						show(true)
						S.anim(0.6, function(a)
							place(P + UP * (6 * 4 * a * (1 - a)), true)
						end)
						S.say(mole, "CHE RUMORE!", PINK, 0.8)
						S.show("glyphs", P + UP * 3, { tx = "!", c = PINK, n = 6, mode = "burst" })
						S.show("props", P + UP, { mode = "cube", c = DIRT, n = 10, size = 0.5 })
						S.fx("uproot", { pos = P, r = 3 })
						S.hit(u, P, 3.5, 6 * k, { knock = 10, up = 22, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						show(false)
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							S.warn(P + d * (2.5 * i) + side * ((i % 2) * 2 - 1), 2.8, 0.55 + (i - 1) * 0.25, DIRT)
						end
					end },
				})
				-- i mucchietti della fuga, uno dopo l'altro
				for i = 1, 3 do
					G.after(2.05 + (i - 1) * 0.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = P + d * (2.5 * i) + side * ((i % 2) * 2 - 1)
						local hill = S.part({ shape = "Ball", size = Vector3.new(3, 1.8, 3), color = DIRT, mat = "Ground", life = 1.4, cf = CFrame.new(Q) })
						S.fade(hill, 1.3)
						S.show("label", Q + UP * 4, { tx = "PUF!", c = DIRT, size = 0.8 })
						S.fx("thud", { pos = Q, r = 2.5 })
						S.hit(u, Q, 2.8, 3 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
						if i == 3 then
							show(true)
							place(Q + UP * 0.6, false)
							S.say(nose, "QUI NON TORNO PIU'!", PINK, 0.9)
							G.after(0.7, function()
								show(false)
							end, "scacciatalpe saluto")
						end
					end, "scacciatalpe mucchio")
				end
			end, "scacciatalpe")
		end,
	}
end
