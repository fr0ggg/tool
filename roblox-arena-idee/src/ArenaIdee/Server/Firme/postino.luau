-- POSTINO (stella F, shoot): le lettere affilate partono come sempre. Al primo colpo e poi ogni tre, "POSTA
-- PER TE!": sotto il nemico si accende un cerchio e spunta da terra una cassetta delle lettere rossa a
-- bocca aperta. "GNAM!" se lo mangia (stordito), lo mastica brontolando "MMMF... AFFRANCATURA INSUFFICIENTE!"
-- e poi "RISPEDITO!": lo sputa in aria in una pioggia di buste. Poi la cassetta torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOXRED = Color3.fromRGB(210, 35, 35)
	local PAPER = Color3.fromRGB(245, 240, 225)

	local function mailbox(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or BOXRED)
		local P = S.ground(G.pos(e))
		local R = 3.2
		S.warn(P, R, 0.7, c)
		S.say(u.model, "POSTA PER TE!", c, 0.8)
		local body = S.part({ size = Vector3.new(2.8, 4, 2.8), color = c, mat = "Metal", life = 2.8, cf = CFrame.new(P - UP * 2.2) })
		local lid = S.lid(body, { size = Vector3.new(3, 0.35, 3), pos = Vector3.new(0, 2.15, 0), hinge = Vector3.new(0, 0, 1.5), color = c, mat = "Metal" })
		local slot = S.part({ size = Vector3.new(1.6, 0.25, 0.1), color = Color3.fromRGB(20, 20, 20), life = 2.8 })
		local st = { y = -2.2, eaten = {} }
		local function put(wob)
			if body.Parent then
				body.CFrame = CFrame.new(P + UP * st.y) * CFrame.Angles(0, 0, wob or 0)
				slot.CFrame = body.CFrame * CFrame.new(0, 0.9, -1.45)
			end
		end
		put()
		S.seq({
			-- spunta a bocca aperta e lo mangia
			{ 0.7, function()
				if not (u.alive and body.Parent) then
					return
				end
				lid:open(0.12, 120)
				S.anim(0.18, function(a)
					st.y = -2.2 + 4.2 * S.ease.back(a)
					put()
				end)
				S.show("label", P + UP * 6, { tx = "GNAM!", c = c, size = 1.2 })
				local _, list = S.hit(u, P, R, 5 * k, { knock = 0, up = 6, stun = 0.9, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					st.eaten[#st.eaten + 1] = list[i].u
				end
			end },
			{ 0.9, function()
				if body.Parent then
					lid:close(0.12)
					S.say(body, "MMMF... AFFRANCATURA INSUFFICIENTE!", PAPER, 0.8)
					S.warn(P, R, 0.7, c)
					S.anim(0.7, function(a)
						put(math.sin(a * 30) * 0.12)
					end)
				end
			end },
			-- rispedito al mittente
			{ 1.6, function()
				if not body.Parent then
					return
				end
				lid:open(0.1, 130)
				S.show("label", P + UP * 7, { tx = "RISPEDITO!", c = PAPER, size = 1.2 })
				S.show("props", P + UP * 3, { mode = "cube", c = PAPER, n = 10, size = 0.5 })
				S.show("confetti", P + UP * 4, { c = PAPER, c2 = c, n = 20 })
				for i = 1, #st.eaten do
					local v = st.eaten[i]
					if u.alive and v.alive then
						S.hitOne(u, v, 7 * k, { knock = 35, up = 45, fx = item.fx, bag = w })
					end
				end
			end },
			{ 2.2, function()
				if body.Parent then
					lid:close(0.1)
					S.anim(0.4, function(a)
						st.y = 2 - 4.4 * a
						put()
					end, function()
						S.remove(body)
						S.remove(slot)
					end)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			mailbox(ps, item, w)
		end,
	}
end
