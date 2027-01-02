-- TAPPARELLA (stella J, strike): davanti al nemico spuntano il cassonetto e le due guide di una
-- tapparella, e a terra si accende la striscia dove cadra'. "TRRRRR...": le stecche scendono una alla
-- volta, ma a meta' "SI E' INCASTRATA!". Qualcuno tira la cinghia: "TIRA!" e la tapparella crolla giu'
-- di colpo, "SBAM!". Risale svelta, ricade un'altra volta e ci resta appeso il cartello "CHIUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 235)
	local GREY = Color3.fromRGB(170, 175, 180)
	local STRAP = Color3.fromRGB(215, 195, 150)
	local N = 7
	local STEP = 0.95

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local slatC = item.colors[1] or WHITE
			local frameC = item.colors[2] or GREY
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local W = 9 * z
				local L = 3.4
				local CF = S.face(P, d)
				local box = S.part({ size = Vector3.new(W + 0.8, 1.2, 1.3), color = frameC, mat = "Metal", life = L, cf = CF * CFrame.new(0, 7.6, 0) })
				S.part({ size = Vector3.new(0.4, 7.2, 0.6), color = frameC, mat = "Metal", life = L, cf = CF * CFrame.new(-W / 2 - 0.2, 3.6, 0) })
				S.part({ size = Vector3.new(0.4, 7.2, 0.6), color = frameC, mat = "Metal", life = L, cf = CF * CFrame.new(W / 2 + 0.2, 3.6, 0) })
				local strap = S.part({ size = Vector3.new(0.3, 4, 0.08), color = STRAP, mat = "Fabric", life = L })
				local slats = {}
				for i = 1, N do
					slats[i] = S.part({ size = Vector3.new(W, STEP - 0.08, 0.25), color = slatC, mat = "Metal", transp = 1, life = L })
				end
				local st = { n = 0, pull = 0 }
				S.fx("spawn", { c = frameC, pos = P + UP * 7, r = 4 })
				S.loop(function(dt, t)
					if not (box.Parent and S.alive(rec)) then
						return false
					end
					for i = 1, N do
						local s = slats[i]
						if i <= st.n + 0.01 then
							s.Transparency = 0
							s.CFrame = CF * CFrame.new(0, 7 - (st.n - i + 0.5) * STEP, 0)
						else
							s.Transparency = 1
							s.CFrame = CF * CFrame.new(0, 7.4, 0)
						end
					end
					strap.CFrame = CF * CFrame.new(W / 2 + 0.7, 5 - st.pull, -0.3)
					return t < L and not st.done
				end, L)
				local a0, b0 = P - side * W / 2, P + side * W / 2
				local function lane(t)
					S.part({ size = Vector3.new(W, 0.1, 2.4), color = c, neon = true, transp = 0.5, life = t, cf = CF * CFrame.new(0, 0.08, 0) })
					S.warn(P, 3, t, c)
				end
				local function slam(dmg, opts, txt)
					local n0 = st.n
					S.anim(0.12, function(a)
						st.n = n0 + (N - n0) * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8.5, { tx = txt, c = c, size = 1.3 })
						S.fx("thud", { pos = P, r = 4 })
						S.shake(P, 0.5)
						S.line(u, a0, b0, 1.8, dmg, opts)
					end)
				end
				lane(1.1)
				S.say(box, "TRRRRR...", slatC, 0.8)
				S.anim(0.6, function(a)
					st.n = 3 * a
				end)
				S.seq({
					{ 0.7, function()
						if S.alive(rec) then
							S.say(P + UP * 9.5, "SI E' INCASTRATA!", c, 0.9)
						end
					end },
					{ 0.85, function()
						S.anim(0.25, function(a)
							st.pull = 1.5 * a
							st.n = 3 + math.sin(a * 18) * 0.15
						end)
						S.show("label", P + side * (W / 2 + 1) + UP * 6, { tx = "TIRA!", c = STRAP, size = 0.9 })
					end },
					{ 1.1, function()
						st.pull = 0
						slam(10 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec }, "SBAM!")
					end },
					{ 1.6, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.4, function(a)
							st.n = N * (1 - a)
						end)
						S.show("label", P + UP * 9, { tx = "TRRR!", c = slatC, size = 0.8 })
						lane(0.75)
					end },
					{ 2.35, function()
						slam(6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec }, "SBAM!")
					end },
					{ 2.55, function()
						if not S.alive(rec) then
							return
						end
						local sign = S.part({ size = Vector3.new(2.6, 1.2, 0.1), color = Color3.fromRGB(200, 40, 40), life = 1, cf = CF * CFrame.new(0, 4, -0.25) })
						S.say(sign, "CHIUSO!", WHITE, 0.9)
					end },
					{ 3, function()
						st.done = true
						S.fade(box, 0.3)
						S.fade(strap, 0.3)
						for i = 1, N do
							if slats[i].Parent then
								S.fade(slats[i], 0.3)
							end
						end
					end },
				})
			end, "tapparella")
		end,
	}
end
