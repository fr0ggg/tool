-- PRIGIONE DI GHIACCIO (stella M, trap): le due trappole-cubetto restano a terra come sempre. In piu' sul
-- nemico cala dal cielo un blocco di ghiaccio (cerchio azzurro = avviso) che lo chiude dentro, "FERMO IN
-- POSA!". Arrivano scalpello e martelletto dello scultore: "TIC! TIC! TIC!", volano schegge, e il blocco
-- diventa un CIGNO di ghiaccio con lui dentro. "VOILA'!": il cigno apre le ali e va in mille pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local WOOD = Color3.fromRGB(150, 100, 60)

	local function carve(rec, u, spot)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local c2 = item.colors[2] or Color3.fromRGB(235, 248, 255)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.1
		local top = P + UP * 22
		local block = S.part({ size = Vector3.new(5, 6, 5), cf = S.face(top, d), color = c, mat = "Ice", transp = 0.3, life = L })
		S.warn(P, 3.2, 0.6, c)
		S.say(P + UP * 8, "FERMO IN POSA!", c, 0.7)
		S.anim(0.6, function(a)
			if block.Parent then
				block.CFrame = S.face(top:Lerp(P + UP * 3, a * a), d)
			end
		end)
		local chisel = S.part({ size = Vector3.new(0.35, 0.35, 2.2), color = STEEL, mat = "Metal", life = L })
		local mallet = S.part({ size = Vector3.new(1.1, 1.1, 1.7), color = WOOD, mat = "Wood", life = L })
		local a0 = math.atan2(-d.Z, -d.X)
		local st = { ang = a0, swing = 1, on = false }
		S.loop(function()
			if not chisel.Parent then
				return false
			end
			if not st.on then
				chisel.CFrame = CFrame.new(P - UP * 30)
				mallet.CFrame = CFrame.new(P - UP * 30)
				return true
			end
			local sd = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local tip = P + UP * 3.6 + sd * 2.4
			local cp = tip + sd * 1.1
			chisel.CFrame = CFrame.lookAt(cp, tip)
			mallet.CFrame = CFrame.lookAt(cp + sd * (1.5 + 1.8 * st.swing) + UP * 0.2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			return S.alive(rec)
		end, L)
		local swan = {}
		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CLONK!", c = c, size = 1.1 })
				S.fx("poof", { c = c2, pos = P + UP, r = 3 })
				S.hit(u, P, 3.2, 5 * k, { knock = 0, freeze = 2.2, fx = item.fx, bag = rec })
				S.warn(P, 3, 1.4, c)
				st.on = true
			end },
			{ 0.85, function()
				for i = 1, 3 do
					G.after((i - 1) * 0.4, function()
						if not (S.alive(rec) and u.alive and block.Parent) then
							return
						end
						st.ang = a0 + (i - 1) * 1.4
						S.anim(0.15, function(a)
							st.swing = 1 - a
						end, function()
							st.swing = 1
							S.show("label", P + UP * (6 + i * 0.6), { tx = "TIC!", c = STEEL, size = 0.8 })
							S.show("sparkle", P + UP * 3.5, { c = c2, n = 6 })
							block.Size = block.Size - Vector3.new(0.5, 0.35, 0.5)
							S.hit(u, P, 3, 2 * k, { knock = 0, freeze = 0.6, fx = item.fx, bag = rec })
						end)
					end, "prigione di ghiaccio tic")
				end
			end },
			{ 2.05, function()
				if not S.alive(rec) then
					return
				end
				S.remove(block)
				st.on = false
				swan[1] = S.part({ shape = "Ball", size = Vector3.new(4, 3.2, 5.4), cf = S.face(P + UP * 2, d), color = c, mat = "Ice", transp = 0.25, life = 1.4 })
				swan[2] = S.part({ size = Vector3.new(0.9, 4, 0.9), cf = S.face(P + d * 1.9 + UP * 4.6, d) * CFrame.Angles(-0.25, 0, 0), color = c, mat = "Ice", transp = 0.25, life = 1.4 })
				swan[3] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), cf = CFrame.new(P + d * 2.4 + UP * 6.7), color = c, mat = "Ice", transp = 0.25, life = 1.4 })
				swan[4] = S.part({ size = Vector3.new(0.4, 0.4, 1.1), cf = S.face(P + d * 3.3 + UP * 6.6, d), color = c2, neon = true, life = 1.4 })
				for s = -1, 1, 2 do
					swan[#swan + 1] = S.part({ size = Vector3.new(0.3, 2.4, 3.6), cf = S.face(P + side * s * 2 + UP * 2.6, d), color = c2, mat = "Ice", transp = 0.2, life = 1.4 })
				end
				S.say(P + UP * 9, "VOILA'!", c2, 0.7)
				S.show("sparkle", P + UP * 4, { c = c2, n = 10 })
				S.warn(P, 5, 0.65, c)
			end },
			{ 2.55, function()
				for s = 1, 2 do
					local w = swan[4 + s]
					if w and w.Parent then
						local base = w.CFrame
						local sg = s == 1 and -1 or 1
						S.anim(0.15, function(a)
							if w.Parent then
								w.CFrame = base * CFrame.Angles(0, 0, sg * 1.1 * a) + side * sg * a * 1.2 + UP * a * 1.2
							end
						end)
					end
				end
			end },
			{ 2.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "CRASH!", c = c, size = 1.4 })
				S.fx("nova", { c = c, pos = P + UP * 2, r = 5 })
				S.shake(P, 0.4)
				S.hit(u, P, 5, 7 * k, { knock = 26, up = 12, fx = item.fx, bag = rec })
				for i = 1, #swan do
					local p = swan[i]
					if p.Parent then
						local a = math.random() * math.pi * 2
						S.fly(p, p.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 8) + UP * 0.5, 0.5, 4)
						S.fade(p, 0.6)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			S.base(u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive then
					carve(rec, u, spot)
				end
			end, "prigione di ghiaccio")
		end,
	}
end
