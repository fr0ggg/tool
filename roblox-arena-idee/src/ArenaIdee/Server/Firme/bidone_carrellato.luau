-- BIDONE CARRELLATO (stella N, mount): sfrecci dentro al bidone a rotelle come sempre. Ogni tanto pero'
-- inchioda, "SKRRT!", e dentro qualcosa si agita: il coperchio sbatacchia, "TUMP! TUMP!", e da sotto
-- spuntano due occhietti gialli che fissano il nemico (il cerchio e' l'avviso). Poi il coperchio salta su e
-- ne esce come una molla il GATTO DI STRADA che ci abita: vola ad arco sul nemico, "MIAOOO!", lo travolge a
-- zampe larghe e con un balzo torna a casa nel bidone: "SSST... QUI CI ABITO IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(235, 150, 60)
	local EYE = Color3.fromRGB(255, 230, 60)

	local function cat(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cV = item.colors[1] or Color3.fromRGB(60, 130, 60)
		local c = G.fxColor(item.fx, EYE)
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		local L = 3
		local lid = S.lid(model, { size = Vector3.new(h * 0.8, 0.35, h * 0.8), pos = Vector3.new(0, h * 0.55, 0), color = cV })
		S.remove(lid.part, L)
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, neon = true, transp = 1, life = L })
		end
		local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.3, 2.4), color = FUR, transp = 1, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.2, 1.2), color = FUR, transp = 1, life = L })
		local earL = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.6, 0.5), color = FUR, transp = 1, life = L })
		local earR = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.6, 0.5), color = FUR, transp = 1, life = L })
		local tail = S.part({ size = Vector3.new(0.3, 0.3, 1.6), color = FUR, transp = 1, life = L })
		local catParts = { body, head, earL, earR, tail }
		local top = me.pos + UP * (h * 0.6)
		-- at: dove sta il gatto; peek: occhietti accesi; out: gatto visibile
		local st = { at = top, peek = false, out = false }
		S.loop(function(dt, tt)
			if not (body.Parent and model.Parent) then
				return false
			end
			local look = S.face(top, d)
			for i = 1, 2 do
				eyes[i].Transparency = st.peek and 0 or 1
				eyes[i].CFrame = look * CFrame.new((i - 1.5) * 0.6, 0.15, -h * 0.25)
			end
			local cf = CFrame.lookAt(st.at, st.at + d + UP * 0.2)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 0.5, -1.3)
			earL.CFrame = head.CFrame * CFrame.new(-0.35, 0.65, 0) * CFrame.Angles(0, math.pi / 2, 0)
			earR.CFrame = head.CFrame * CFrame.new(0.35, 0.65, 0) * CFrame.Angles(0, math.pi / 2, 0)
			tail.CFrame = cf * CFrame.new(0, 0.6, 1.4) * CFrame.Angles(0.8 + math.sin(tt * 10) * 0.3, 0, 0)
			for i = 1, #catParts do
				catParts[i].Transparency = st.out and 0 or 1
			end
			return tt < L - 0.05
		end, L)
		S.say(model, "SKRRT!", cV, 0.5)
		S.show("smoke", me.pos, { c = Color3.fromRGB(200, 200, 200), n = 4 })
		S.seq({
			{ 0.35, function()
				lid:open(0.1, 25)
				S.show("label", top + UP * 2, { tx = "TUMP!", c = cV, size = 0.8 })
			end },
			{ 0.5, function()
				lid:close(0.1)
			end },
			{ 0.7, function()
				lid:open(0.1, 30)
				st.peek = true
				S.show("label", top + UP * 2.5, { tx = "TUMP!", c = cV, size = 0.9 })
				S.warn(P, 3.6, 1.0, c)
			end },
			{ 1.4, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.peek = false
				st.out = true
				lid:open(0.15, 140)
				S.say(top + UP * 3, "MIAOOO!", FUR, 0.6)
				local A = top
				S.anim(0.4, function(a)
					st.at = A:Lerp(P + UP * 1, a) + UP * math.sin(a * math.pi) * 5
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "ZAMPATA!", c = FUR, size = 1.3 })
					S.show("glyphs", P + UP * 3, { tx = "★", c = EYE, n = 5, mode = "orbit", r = 2 })
					S.shake(P, 0.3)
					S.hit(me, P, 3.6, 10 * k, { knock = 20, up = 6, stun = 0.5, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.0, function()
				local A = st.at
				S.anim(0.45, function(a)
					st.at = A:Lerp(top, a) + UP * math.sin(a * math.pi) * 4
				end, function()
					st.out = false
					lid:close(0.12)
				end)
			end },
			{ 2.55, function()
				S.say(model, "SSST... QUI CI ABITO IO!", cV, 0.5)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 26,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return cat(me, t, rec)
				end,
			}
		end,
	}
end
