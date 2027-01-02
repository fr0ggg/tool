-- CAVALIERE SENZA TESTA (stella E, cavalcatura): il cavallo nero carica come sempre, ma accanto alla
-- sella fluttua una testa di zucca intagliata con gli occhi accesi. Ogni 2 s la zucca ride "IH IH IH!",
-- si accende di fuoco e vola a parabola sul nemico (cerchio d'avviso dove cadra'): esplode in fiamme.
-- Subito dopo accanto alla sella ne ricresce un'altra, piccola piccola, che si gonfia ridendo "AH AH AH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUMPKIN = Color3.fromRGB(240, 130, 30)
	local FLAME = Color3.fromRGB(255, 170, 40)
	local STEM = Color3.fromRGB(60, 110, 40)

	return {
		onUnit = function(u, rec)
			local item = rec.item
			local k = S.mul(item)
			local fire = G.fxColor(item.fx, FLAME)
			local size = math.clamp((u.height or 5) * 0.32, 1.4, 3)
			local head = S.part({ shape = "Ball", size = Vector3.new(size, size * 0.85, size), color = PUMPKIN, mat = "SmoothPlastic" })
			local stem = S.part({ size = Vector3.new(0.25, 0.5, 0.25), color = STEM })
			local eyes = {}
			for i = 1, 2 do
				eyes[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.1), color = fire, neon = true })
			end
			local st = { mode = "ride", grow = 1, pos = nil }
			local function seat()
				local cf = S.cf(u.model)
				return (cf * CFrame.new((u.height or 5) * 0.45, (u.height or 5) * 0.9, 0)).Position
			end
			S.loop(function(dt, t)
				if not (u.alive and u.model and u.model.Parent and S.alive(rec)) then
					S.remove(head)
					S.remove(stem)
					S.remove(eyes[1])
					S.remove(eyes[2])
					return false
				end
				local p
				if st.mode == "ride" then
					p = seat() + UP * math.sin(t * 3) * 0.3
				else
					p = st.pos or seat()
				end
				local s = size * st.grow
				head.Size = Vector3.new(s, s * 0.85, s)
				local face = u.facing or Vector3.new(0, 0, -1)
				local cf = CFrame.lookAt(p, p + face) * CFrame.Angles(0, math.sin(t * 2) * 0.4, 0)
				head.CFrame = cf
				stem.CFrame = cf * CFrame.new(0, s * 0.45, 0)
				for i = 1, 2 do
					eyes[i].Size = Vector3.new(0.35, 0.35, 0.1) * st.grow
					eyes[i].CFrame = cf * CFrame.new((i == 1 and -1 or 1) * s * 0.2, s * 0.1, -s * 0.48)
				end
				return true
			end, 30)
			u.special = {
				every = 2.2,
				range = 40,
				pause = 0.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					if st.mode ~= "ride" or not (t and t.alive and S.alive(rec)) then
						return false
					end
					local tp = S.ground(G.pos(t))
					S.warn(tp, 4, 0.75, fire)
					S.say(head, "IH IH IH!", fire, 0.7)
					head.Color = fire
					head.Material = Enum.Material.Neon
					local from = head.Position
					st.mode = "fly"
					st.pos = from
					S.anim(0.75, function(a)
						st.pos = from:Lerp(tp + UP * 0.8, a) + UP * (9 * a * (1 - a))
					end, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.fx("boom", { pos = tp, r = 4, c = fire })
						S.show("smoke", tp, { c = Color3.fromRGB(80, 60, 50), n = 5 })
						S.hit(me, tp, 4, 6 * k, { knock = 25, up = 10, burn = 1.5, fx = item.fx, bag = rec })
						-- ne ricresce un'altra accanto alla sella
						head.Color = PUMPKIN
						head.Material = Enum.Material.SmoothPlastic
						st.mode = "ride"
						st.grow = 0.15
						S.anim(0.5, function(a)
							st.grow = 0.15 + 0.85 * S.ease.back(a)
						end)
						S.say(head, "AH AH AH!", fire, 0.8)
					end)
					return true
				end,
			}
		end,
	}
end
