-- CAPPELLO PIUMATO (stella Q, buff): leggero come la piuma, salti lunghi e cadi piano, come sempre. In piu'
-- sopra il nemico passa un uccellino che regala una piuma di quelle che perde da solo ("NE HO TANTE!") e
-- accanto spunta una PALLA DI FERRO: "ESPERIMENTO! CHI CADE PRIMA?" (il cerchio e' l'avviso). Sorpresa: la
-- palla sale piano piano come un palloncino ("BOH?") e la piuma piomba giu' come un macigno, "TONK!". Poi la
-- palla si ricorda della gravita' ("...AH, GIUSTO!") e ricade anche lei: "DONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 80, 200)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local IRON = Color3.fromRGB(70, 72, 80)
	local BIRD = Color3.fromRGB(110, 180, 240)

	local function experiment(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PURPLE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = BIRD, life = 1.6 })
		local beak = S.part({ size = Vector3.new(0.3, 0.3, 0.6), color = Color3.fromRGB(255, 180, 60), life = 1.6 })
		local wL = S.part({ size = Vector3.new(1.4, 0.15, 0.8), color = BIRD, life = 1.6 })
		local wR = S.part({ size = Vector3.new(1.4, 0.15, 0.8), color = BIRD, life = 1.6 })
		local A = P - side * 14 + UP * 13
		local B = P + side * 14 + UP * 13
		S.anim(1.5, function(a)
			local p = A:Lerp(B, a)
			local cf = CFrame.lookAt(p, p + side)
			local f = math.sin(a * 40) * 0.8
			body.CFrame = cf
			beak.CFrame = cf * CFrame.new(0, 0, -0.85)
			wL.CFrame = cf * CFrame.new(-0.6, 0.2, 0) * CFrame.Angles(0, 0, f) * CFrame.new(-0.6, 0, 0)
			wR.CFrame = cf * CFrame.new(0.6, 0.2, 0) * CFrame.Angles(0, 0, -f) * CFrame.new(0.6, 0, 0)
		end)
		S.say(P + UP * 15, "NE HO TANTE!", BIRD, 0.8)
		local vane = S.part({ size = Vector3.new(0.15, 1.3, 4.6), color = cP, mat = "Fabric", transp = 1, life = L })
		local shaft = S.part({ size = Vector3.new(0.18, 0.18, 5.4), color = cW, transp = 1, life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(3.6, 3.6, 3.6), color = IRON, mat = "Metal", transp = 1, life = L })
		local F = P + side * 0.8
		local Bp = P - side * 4.5
		local st = { fy = 11, by = 11, sway = 1 }
		S.loop(function(dt, t)
			if not vane.Parent then
				return false
			end
			local sw = math.sin(t * 5) * st.sway
			local fp = F + UP * st.fy + side * sw * 1.5
			local cf = CFrame.lookAt(fp, fp + d) * CFrame.Angles(0, 0, sw * 0.5) * CFrame.Angles(0.15 * sw, 0, 0)
			vane.CFrame = cf * CFrame.new(0, 0.5, 0)
			shaft.CFrame = cf
			ball.CFrame = CFrame.new(Bp + UP * st.by + side * math.sin(t * 2) * 0.3 * (1 - st.sway))
			return u.alive
		end, L)
		S.seq({
			{ 0.55, function()
				vane.Transparency = 0
				shaft.Transparency = 0
				ball.Transparency = 0
				S.fx("poof", { c = cW, pos = Bp + UP * 11, r = 2 })
				S.show("label", P + UP * 15, { tx = "ESPERIMENTO! CHI CADE PRIMA?", c = cP, size = 0.9 })
				S.warn(P, 3.6, 1.05, c)
			end },
			{ 1.2, function()
				S.say(ball, "BOH?", cW, 0.8)
				S.anim(1.2, function(a)
					st.by = 11 + 7 * a
				end)
				st.sway = 0
				S.anim(0.2, function(a)
					st.fy = 11 - 10.3 * a * a
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TONK!", c = cP, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.6 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.6, 9 * k, { knock = 4, stun = 1, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				S.say(ball, "...AH, GIUSTO!", cW, 0.7)
				S.warn(P, 3.8, 0.75, c)
				S.anim(0.5, function(a)
					st.by = 18 - 2 * math.sin(a * math.pi)
				end, function()
					local B0 = Bp
					S.anim(0.22, function(a)
						Bp = B0:Lerp(P, a)
						st.by = 18 - 16.2 * a * a
					end)
				end)
			end },
			{ 3.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "DONG!", c = IRON, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.8 })
				S.hit(u, P, 3.8, 6 * k, { knock = 14, up = 8, fx = item.fx, bag = bag })
				S.fade(ball, 0.5)
				S.fade(vane, 0.5)
				S.fade(shaft, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				experiment(ps, item)
			end, "cappello_piumato")
		end,
	}
end
