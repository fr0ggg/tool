-- SCIROCCO (stella K, aura): il vento caldo dal deserto che cuoce i nemici e ti fa correre resta. In piu'
-- dietro al nemico spunta un filo del bucato con un LENZUOLO bagnato che sbatte, "FLAP FLAP". Il vento
-- rovente lo asciuga in un attimo tra gli sbuffi di vapore, finche' diventa rigido come un'asse:
-- "SECCO STECCHITO!". Prende la rincorsa e gli molla una sventola, "SBAM!" (il cerchio avvisa), poi si
-- stacca dalle mollette, gli cade addosso di piatto ancora caldo, "SBADABAM!", e si sbriciola in polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WET = Color3.fromRGB(170, 195, 215)
	local DRY = Color3.fromRGB(255, 240, 205)
	local POLE = Color3.fromRGB(150, 110, 70)
	local PIN = Color3.fromRGB(80, 200, 120)
	local HOT = Color3.fromRGB(255, 130, 40)

	local function sheet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(235, 200, 130)
		local cH = G.fxColor(item.fx, item.colors[2] or HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = S.ground(P + d * 2.5)
		local H = L + UP * 6
		local poles = {
			S.part({ size = Vector3.new(0.4, 6.4, 0.4), color = POLE, mat = "Wood", life = 3.6, cf = CFrame.new(L + side * 4.2 + UP * 3.2) }),
			S.part({ size = Vector3.new(0.4, 6.4, 0.4), color = POLE, mat = "Wood", life = 3.6, cf = CFrame.new(L - side * 4.2 + UP * 3.2) }),
		}
		local line = S.part({ size = Vector3.new(0.1, 0.1, 8.4), color = Color3.fromRGB(240, 240, 240), life = 3.6, cf = CFrame.lookAt(H, H + side) })
		local cloth = S.part({ size = Vector3.new(7, 4.5, 0.15), color = WET, mat = "Fabric", life = 3.6 })
		local pins = {
			S.part({ size = Vector3.new(0.3, 0.8, 0.3), color = PIN, life = 3.6 }),
			S.part({ size = Vector3.new(0.3, 0.8, 0.3), color = PIN, life = 3.6 }),
		}
		-- phi = rotazione attorno al filo (+ indietro, - verso il nemico), flap = sbattere, dry = asciutto
		local st = { phi = 0, flap = 1, dry = 0, free = false }
		local hinge = CFrame.lookAt(H, H + d)
		S.loop(function(dt, t)
			if not cloth.Parent then
				return false
			end
			for i = 1, 2 do
				pins[i].CFrame = hinge * CFrame.new((i - 1.5) * 4.4, 0, 0)
			end
			if st.free then
				return true
			end
			local f = st.flap * (0.35 * math.sin(t * 13) + 0.15 * math.sin(t * 29))
			cloth.CFrame = hinge * CFrame.Angles(st.phi + f, 0, 0) * CFrame.new(0, -2.25, 0)
			cloth.Color = WET:Lerp(DRY, st.dry)
			return true
		end, 3.6)
		S.say(u.model, "CHE CALDO...", cS, 0.7)
		S.say(line, "FLAP FLAP", WET, 0.7)
		S.fx("cone", { c = cS, dir = d, from = G.pos(u), range = 12 })
		S.anim(0.6, function(a)
			st.dry = a
			st.flap = 1 - a
			st.phi = -0.25 * a
		end)
		S.seq({
			{ 0.25, function()
				S.show("smoke", H - UP * 2, { c = Color3.fromRGB(245, 245, 245), n = 8, r = 3 })
			end },
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.say(line, "SECCO STECCHITO!", cH, 0.8)
				S.warn(P, 4.5, 0.7, cH)
				S.anim(0.3, function(a)
					st.phi = -0.25 + 1.05 * S.ease.out(a)
				end)
			end },
			{ 0.95, function()
				S.anim(0.2, function(a)
					st.phi = 0.8 - 2.1 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBAM!", c = DRY, size = 1.2 })
					S.hit(u, S.ground(P + d * 2), 4.5, 6 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				local Q = S.ground(e.alive and G.pos(e) or P)
				S.warn(Q, 4, 0.7, cH)
				S.say(pins[1], "MOLLA!", PIN, 0.6)
				S.seq({ { 0.15, function()
					if not cloth.Parent then
						return
					end
					st.free = true
					local p0 = cloth.Position
					local rot0 = cloth.CFrame - p0
					local flat = S.face(Q, d) * CFrame.Angles(-math.pi / 2, 0, 0)
					local rot1 = flat - flat.Position
					S.anim(0.45, function(a)
						local p = p0:Lerp(Q + UP * 0.3, a) + UP * (4 * 4 * a * (1 - a))
						cloth.CFrame = CFrame.new(p) * rot0:Lerp(rot1, a)
						cloth.Color = DRY:Lerp(cH, a * 0.5)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", Q + UP * 6, { tx = "SBADABAM!", c = cH, size = 1.3 })
						S.shake(Q, 0.7)
						S.hit(u, Q, 4, 5 * k, { knock = 10, stun = 0.5, burn = 1.5, fx = item.fx, bag = bag })
						G.after(0.3, function()
							S.show("props", Q + UP, { mode = "cube", c = DRY, c2 = cS, n = 10, size = 0.4 })
							S.fade(cloth, 0.3)
						end, "scirocco briciole")
					end)
				end } })
			end },
			{ 2.7, function()
				S.fade(poles[1], 0.4)
				S.fade(poles[2], 0.4)
				S.fade(line, 0.4)
				S.fade(pins[1], 0.4)
				S.fade(pins[2], 0.4)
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
				sheet(ps, item)
			end, "scirocco")
		end,
	}
end
