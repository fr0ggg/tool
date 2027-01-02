-- PUGNOMETRO (stella I, buff): i sei secondi di colpi da campione restano. In piu' davanti a te spunta
-- la macchina del luna park: il cuscinetto rosso cala giu' ("PRONTI?"), tu tiri il pugno, SBAM!, e la
-- colonna di lucine sale dal verde al rosso fino in cima: "DRIIIN! RECORD!". Il colpo e' cosi' forte che
-- il cuscinetto si stacca, schizza lungo la corsia accesa fino al nemico ("SBONK!") e poi rimbalza
-- indietro dentro la macchina: "CLONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 45)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local OFF = Color3.fromRGB(50, 50, 60)
	local NL = 6

	local function machine(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local red = item.colors[1] or RED
		local white = item.colors[2] or WHITE
		local look = u.root.CFrame.LookVector
		local fwd = Vector3.new(look.X, 0, look.Z)
		fwd = (fwd.Magnitude > 0.01) and fwd.Unit or Vector3.new(0, 0, -1)
		local M = S.ground(G.pos(u) + fwd * 5)
		local face = S.face(M, -fwd)
		local L = 3.4
		local cab = S.part({ size = Vector3.new(2.4, 6, 1.4), color = red, life = L, cf = face * CFrame.new(0, 3, 0) })
		local bell = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GOLD, mat = "Metal", life = L, cf = face * CFrame.new(0, 6.7, 0) })
		local lamps = {}
		for i = 1, NL do
			lamps[i] = S.part({ size = Vector3.new(1, 0.55, 0.2), color = OFF, life = L, cf = face * CFrame.new(0, 2.4 + i * 0.6, -0.75) })
		end
		local pad = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = red, mat = "Fabric", life = L })
		local st = { arm = -1.4 }
		local hinge = face * CFrame.new(0, 2.6, -0.7)
		local function placePad()
			if pad.Parent then
				pad.CFrame = hinge * CFrame.Angles(st.arm, 0, 0) * CFrame.new(0, -1.3, -0.4)
			end
		end
		placePad()
		S.fx("build", { c = red, pos = M, r = 2 })
		S.say(cab, "PRONTI?", white, 0.6)
		S.anim(0.3, function(a)
			st.arm = -1.4 * (1 - a)
			placePad()
		end)
		local glove = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = white, life = 0.8 })
		local start = G.pos(u) + UP * 1.5 + fwd * 1
		glove.CFrame = CFrame.new(start)
		local P, d
		S.seq({
			{ 0.4, function()
				if not (u.alive and pad.Parent) then
					return
				end
				S.fly(glove, G.pos(u) + UP * 1.5 + fwd * 1, pad.Position - fwd * 0.9, 0.12, 0, function()
					S.remove(glove)
					S.show("label", pad.Position + UP * 2, { tx = "SBAM!", c = white, size = 0.9 })
					S.anim(0.2, function(a)
						st.arm = 0.6 * math.sin(a * math.pi)
						placePad()
					end)
					-- la colonna di lucine sale
					for i = 1, NL do
						S.seq({ { i * 0.08, function()
							if lamps[i].Parent then
								lamps[i].Material = Enum.Material.Neon
								lamps[i].Color = Color3.fromRGB(80, 220, 80):Lerp(Color3.fromRGB(255, 50, 40), (i - 1) / (NL - 1))
							end
						end } })
					end
				end)
			end },
			{ 1.05, function()
				if not (u.alive and pad.Parent) then
					return
				end
				S.show("label", bell.Position + UP * 2, { tx = "DRIIIN! RECORD!", c = GOLD, size = 1.2 })
				S.show("sparkle", bell, { c = GOLD, n = 8 })
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or (M + fwd * 14))
				d = G.flatDir(M, P)
				if d.Magnitude < 0.1 then
					d = fwd
				end
				S.part({ size = Vector3.new(2, 0.1, (P - M).Magnitude), color = red, neon = true, transp = 0.5, life = 0.9,
					cf = CFrame.lookAt((M + P) / 2 + UP * 0.08, P + UP * 0.08) })
				S.warn(P, 3, 0.9, red)
				S.anim(0.3, function(a)
					st.arm = -0.4 * a + 0.12 * math.sin(a * 30)
					placePad()
				end)
			end },
			{ 1.95, function()
				if not (u.alive and pad.Parent and P) then
					return
				end
				local A = pad.Position
				local B = P + UP * 2.5
				local seen = {}
				local prev = A
				S.anim(0.25, function(a)
					local p = A:Lerp(B, a)
					pad.CFrame = CFrame.new(p) * CFrame.Angles(a * 6, 0, 0)
					S.sweep(u, prev, p, 1.4, 10 * k, { knock = 30, up = 10, stun = 0.5, fx = item.fx, bag = bag }, seen)
					prev = p
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBONK!", c = red, size = 1.3 })
					S.fx("pop", { c = red, pos = B, r = 2.5 })
					S.hit(u, P, 3, 10 * k, { knock = 30, up = 10, stun = 0.5, fx = item.fx, bag = bag, skip = seen })
					S.fly(pad, B, hinge.Position + UP * 0.5, 0.45, 5, function()
						S.show("label", cab.Position + UP * 4, { tx = "CLONK!", c = white, size = 0.9 })
						S.fade(pad, 0.3)
						S.fade(cab, 0.5)
						S.fade(bell, 0.5)
						for i = 1, NL do
							S.fade(lamps[i], 0.5)
						end
					end, 2)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			machine(ps, item)
		end,
	}
end
