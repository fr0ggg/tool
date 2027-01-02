-- RUBA BANDIERA (stella M, move): lo scatto che fa cadere le monete resta. In piu' sul nemico spunta da
-- terra il palo del "capo" con un guantone bianco che tiene su il fazzoletto rosso: "NUMERO..." "...TRE!"
-- (il cerchio sotto e' l'avviso). Al "PRESO!" il fazzoletto ti vola in mano con un colpo di vento che sbalza
-- chi c'e' sotto e fa piovere monete. Il guantone resta a mani vuote, "EHI!", e il palo gli crolla addosso
-- "TONF!". Tu sventoli il fazzoletto dietro la schiena: "VINTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local POLE = Color3.fromRGB(150, 100, 60)

	local function play(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or Color3.fromRGB(220, 40, 40)
		local cW = item.colors[2] or Color3.new(1, 1, 1)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 205, 60))
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		local T = 3.8
		local H = 7
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.5, 0.5), color = POLE, mat = "Wood", life = T })
		local glove = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.7, 1.2), color = GLOVE, life = T })
		local thumb = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = GLOVE, life = T })
		local rag = S.part({ size = Vector3.new(2.2, 2.2, 0.12), color = cF, mat = "Fabric", life = T })
		local stripe = S.part({ size = Vector3.new(2.25, 0.35, 0.14), color = cW, mat = "Fabric", life = T })
		-- grow = quanto e' uscito il palo; fall = angolo del crollo; ragOn = il fazzoletto e' ancora nel guantone
		local st = { grow = 0, fall = 0, ragOn = true }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local base = S.face(P + UP * (H * (st.grow - 1)), st.fd or d) * CFrame.Angles(-st.fall, 0, 0)
			pole.CFrame = base * CFrame.new(0, H / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local top = base * CFrame.new(0, H + 0.6, 0)
			glove.CFrame = top * CFrame.Angles(0, 0, math.sin(t * 7) * 0.15)
			thumb.CFrame = top * CFrame.new(0.75, 0.2, 0)
			local rcf
			if st.ragOn then
				rcf = top * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, math.sin(t * 9) * 0.5, 0)
			elseif u.alive and u.root then
				rcf = u.root.CFrame * CFrame.new(0, 1, 1.6) * CFrame.Angles(math.sin(t * 12) * 0.4, 0, 0)
			end
			if rcf then
				rag.CFrame = rcf
				stripe.CFrame = rcf * CFrame.new(0, 0, 0.02)
			end
			return t < T - 0.05
		end, T)
		S.anim(0.35, function(a)
			st.grow = S.ease.back(a)
		end)
		S.warn(P, 4.5, 0.9, c)
		S.fx("uproot", { pos = P, r = 2 })
		S.say(P + UP * (H + 3), "NUMERO...", cW, 0.6)
		S.seq({
			{ 0.55, function()
				S.show("label", P + UP * (H + 4), { tx = "...TRE!", c = cF, size = 1.2 })
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				st.ragOn = false
				S.fx("line", { c = c, from = P + UP * (H + 2), to = G.pos(u) + UP, w = 0.4 })
				S.show("label", P + UP * 5, { tx = "PRESO!", c = c, size = 1.4 })
				S.show("ring", P + UP, { c = c, r = 5 })
				S.fx("coins", { pos = P + UP * 2 })
				S.hit(u, P, 4.5, 7 * k, { knock = 12, up = 8, fx = item.fx, bag = bag })
			end },
			{ 1.25, function()
				if not pole.Parent then
					return
				end
				-- il palo crolla verso dove sta il nemico adesso (mira bloccata qui)
				local now = e and e.alive and S.ground(G.pos(e)) or (P + d * 5)
				local dist = (now - P).Magnitude
				if dist > 8 then
					now = P + d * 5
					dist = 5
				end
				st.fd = (dist < 1) and d or G.flatDir(P, now)
				st.Q = P + st.fd * math.clamp(dist, 2.5, 6)
				S.say(glove, "EHI!", GLOVE, 0.7)
				S.warn(st.Q, 3.5, 0.65, Color3.fromRGB(255, 110, 80))
				S.anim(0.65, function(a)
					st.fall = (math.pi / 2) * a * a
				end)
			end },
			{ 1.9, function()
				if not (u.alive and st.Q) then
					return
				end
				local Q = st.Q
				S.show("label", Q + UP * 3, { tx = "TONF!", c = POLE, size = 1.2 })
				S.fx("thud", { pos = Q, r = 3.5 })
				S.shake(Q, 0.7)
				S.hit(u, Q, 3.5, 6 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				if rag.Parent and u.alive then
					S.say(u.model or rag, "VINTO!", cF, 0.9)
					S.show("confetti", G.pos(u) + UP * 3, { c = cF, c2 = cW, n = 12 })
				end
			end },
			{ 3.2, function()
				for _, p in ipairs({ pole, glove, thumb, rag, stripe }) do
					if p.Parent then
						S.fade(p, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				play(ps, item)
			end, "ruba_bandiera")
		end,
	}
end
