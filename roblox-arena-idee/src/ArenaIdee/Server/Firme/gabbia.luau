-- GABBIA (stella F, build): una gabbietta dorata scende dal cielo appesa alla catena sul cerchio del nemico
-- e "CLANG!" lo chiude dentro, incollato. Sul tetto si posa un canarino giallo ("CIP CIP?") che prende fiato
-- e si gonfia come un palloncino mentre attorno si accende l'anello d'avviso... "CIIIIIP!": l'acuto fa
-- saltare tutte le sbarre, che schizzano via e colpiscono chiunque sia vicino. Il canarino vola via felice.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLDC = Color3.fromRGB(235, 190, 60)
	local CANARY = Color3.fromRGB(255, 230, 50)
	local BEAK = Color3.fromRGB(255, 140, 30)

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
			local k = S.mul(item)
			local sz = math.clamp((item.size or 1) / 3 * 1.0, 0.7, 1.4)
			local c = G.fxColor(item.fx, item.colors[1] or GOLDC)
			local r, H = 3 * sz, 6 * sz
			local st = { P = S.ground(spot + dir * 10), y = 22, puff = 1 }
			local bars = {}
			for i = 1, 8 do
				bars[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.25, 0.25), color = c, mat = "Metal", life = 4.2 })
			end
			local top = S.part({ shape = "Cylinder", size = Vector3.new(0.4, r * 2.2, r * 2.2), color = c, mat = "Metal", life = 4.2 })
			local chain = S.part({ size = Vector3.new(0.25, 1, 0.25), color = item.colors[2] or Color3.fromRGB(150, 150, 160), mat = "Metal", life = 4.2 })
			local bird = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.1, 1.4) * sz, color = CANARY, life = 4.2 })
			local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.4) * sz, color = BEAK, life = 4.2 })
			local function put()
				if not top.Parent then
					return
				end
				local base = st.P + UP * st.y
				for i = 1, 8 do
					local b = bars[i]
					if b.Parent and not b:GetAttribute("Free") then
						local a = i * math.pi / 4
						b.CFrame = CFrame.new(base + Vector3.new(math.cos(a) * r, H / 2, math.sin(a) * r)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end
				top.CFrame = CFrame.new(base + UP * H) * CFrame.Angles(0, 0, math.pi / 2)
				local sky = base + UP * (H + 30)
				chain.Size = Vector3.new(0.25, 0.25, 30)
				chain.CFrame = CFrame.lookAt((base + UP * H + sky) / 2, sky)
				local s = st.puff
				bird.Size = Vector3.new(1.2, 1.1, 1.4) * sz * s
				bird.CFrame = S.face(base + UP * (H + 0.6 * sz * s), dir)
				beak.CFrame = bird.CFrame * CFrame.new(0, 0, -0.75 * sz * s)
			end
			put()
			S.seq({
				-- scende sul nemico (cerchio fermo)
				{ 0.2, function()
					local e = S.enemy(u, 55)
					if e then
						st.P = S.ground(G.pos(e))
					end
					S.warn(st.P, r + 0.5, 0.85, c)
					S.anim(0.85, function(a)
						st.y = 22 * (1 - a * a)
						put()
					end)
				end },
				{ 1.05, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", st.P + UP * (H + 3), { tx = "CLANG!", c = c, size = 1.1 })
					S.fx("thud", { pos = st.P, r = r })
					local _, list = S.hit(u, st.P, r + 0.5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.6, 1, u)
					end
					S.say(bird, "CIP CIP?", CANARY, 0.8)
				end },
				-- il canarino prende fiato: anello d'avviso
				{ 1.6, function()
					if not S.alive(rec) then
						return
					end
					S.warn(st.P, 7 * sz + 1, 0.8, CANARY)
					S.say(bird, "HHHHH...", CANARY, 0.7)
					S.anim(0.8, function(a)
						st.puff = 1 + a * 1.2
						put()
					end)
				end },
				{ 2.4, function()
					if not S.alive(rec) then
						return
					end
					st.puff = 1
					put()
					S.show("label", st.P + UP * (H + 4), { tx = "CIIIIIP!", c = CANARY, size = 1.4 })
					S.show("ring", st.P + UP * 2, { c = CANARY, r = 7 * sz + 1, n = 3 })
					S.show("glyphs", st.P + UP * (H + 1), { tx = "~", c = CANARY, n = 6, mode = "burst" })
					S.hit(u, st.P, 7 * sz + 1, 7 * k, { knock = 40, up = 15, fx = item.fx, bag = rec })
					for i = 1, 8 do
						local b = bars[i]
						local a = i * math.pi / 4
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						b:SetAttribute("Free", true)
						S.fly(b, b.Position, S.ground(st.P + out * (9 * sz)) + UP * 0.3, 0.45, 3, function()
							S.fade(b, 0.4)
						end, 2)
					end
					S.fade(top, 0.4)
					S.remove(chain)
				end },
				-- vola via felice
				{ 3.0, function()
					if bird.Parent then
						S.say(bird, "CIP!", CANARY, 0.7)
						local from = bird.Position
						S.fly(bird, from, from + dir * 10 + UP * 14, 0.9, 2, function()
							S.remove(bird)
						end)
						S.fly(beak, beak.Position, from + dir * 10 + UP * 14, 0.9, 2, function()
							S.remove(beak)
						end)
					end
				end },
			})
		end,
	}
end
