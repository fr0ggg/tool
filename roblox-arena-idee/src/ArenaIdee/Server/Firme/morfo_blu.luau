-- MORFO BLU (stella N, shoot): i lampi di ali blu che confondono restano. Al primo colpo e poi ogni
-- quattro davanti al nemico si posa una grossa farfalla tutta MARRONE, con due occhioni disegnati sulle ali
-- che lo fissano: "SONO SOLO UNA FARFALLA MARRONE..." (il cerchio e' l'avviso). Poi gira le ali come due
-- carte: "FLASH!", dall'altra parte sono di un blu accecante che lo abbaglia e lo confonde. Sbatte le ali
-- luccicanti sempre piu' forte (secondo cerchio) e con l'ultimo battito, "BLU!", lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(125, 85, 50)
	local EYE = Color3.fromRGB(250, 220, 120)
	local DARK = Color3.fromRGB(30, 25, 25)

	local function morpho(ps, item)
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
		local cB = item.colors[1] or Color3.fromRGB(40, 140, 255)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local C = P - d * 3 + UP * 4
		local L = 3.2
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.6, 0.6), color = DARK, life = L })
		local W = {}
		for i = 1, 2 do
			W[i] = {
				sg = i == 1 and 1 or -1,
				blue = S.part({ size = Vector3.new(3.2, 3, 0.1), color = cB, neon = true, life = L }),
				brown = S.part({ size = Vector3.new(3.2, 3, 0.1), color = BROWN, life = L }),
				eye = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = EYE, life = L }),
				pupil = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.7, 0.7), color = DARK, life = L }),
			}
		end
		local st = { pos = C + s * 14 + UP * 5, flip = 0, flap = 0.5, amp = 0.5, speed = 9 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local base = CFrame.lookAt(st.pos, st.pos - d)
			body.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			local fl = st.flap + math.sin(t * st.speed) * st.amp
			for i = 1, 2 do
				local w = W[i]
				local hinge = base * CFrame.new(w.sg * 0.3, 0.2, 0) * CFrame.Angles(0, w.sg * fl, 0)
				local card = hinge * CFrame.new(w.sg * 1.7, 0, 0) * CFrame.Angles(0, st.flip, 0)
				w.brown.CFrame = card * CFrame.new(0, 0, -0.06)
				w.blue.CFrame = card * CFrame.new(0, 0, 0.06)
				w.eye.CFrame = card * CFrame.new(0, -0.2, -0.13) * CFrame.Angles(0, math.pi / 2, 0)
				w.pupil.CFrame = card * CFrame.new(0, -0.2, -0.17) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		local p0 = st.pos
		S.anim(0.4, function(a)
			st.pos = p0:Lerp(C, S.ease.out(a))
		end, function()
			st.amp = 0.08
			st.flap = 0.15
			st.speed = 3
		end)
		S.warn(P, 4.5, 0.9, c)
		S.say(C + UP * 2, "SONO SOLO UNA FARFALLA MARRONE...", EYE, 0.9)
		S.seq({
			{ 0.7, function()
				S.anim(0.2, function(a)
					st.flip = math.pi * a
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FLASH!", c = cB, size = 1.4 })
				S.show("flash", P, { c = cB, r = 16 })
				S.flash(C, cB, 6)
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 4, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.warn(P, 6, 0.75, c)
				st.speed = 16
				S.anim(0.75, function(a)
					st.amp = 0.1 + 0.6 * a
					st.flap = 0.15 + 0.3 * a
				end)
				S.show("sparkle", C, { c = cB, n = 10 })
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "BLU!", c = cB, size = 1.5 })
				S.show("ring", P + UP, { c = cB, r = 6, n = 2 })
				S.fx("force", { c = cB, mode = "repel", pos = P, r = 6, time = 0.35 })
				S.hit(u, P, 6, 7 * k, { knock = 26, up = 6, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				local q = st.pos
				S.anim(0.7, function(a)
					st.pos = q + UP * 12 * a + s * 6 * a
				end)
			end },
			{ 2.5, function()
				S.fade(body, 0.3)
				for i = 1, 2 do
					for _, p in pairs(W[i]) do
						if typeof(p) == "Instance" then
							S.fade(p, 0.3)
						end
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			morpho(ps, item)
		end,
	}
end
