-- SEDIA POSSEDUTA (stella L, summon): la sedia che galoppa da sola e travolge resta. Ogni tanto si ferma,
-- batte le zampe e grida "GIOCO DELLE SEDIE!": dal nulla arrivano due sedie fantasma trasparenti che
-- ballano in tondo attorno al nemico, saltellando a tempo di musichetta. Quando il cerchio si accende la
-- sedia urla "STOP!": le due sedie fantasma si tuffano tutte insieme sul posto del nemico per sedersi
-- per prime, "SEDUTO!", e lo sbalzano in aria. La sedia vera ridacchia: "HO VINTO IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(200, 235, 255)

	local function ghostify(m)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Transparency = math.max(d.Transparency, 0.45)
				d.Material = Enum.Material.Neon
			end
		end
	end

	local function play(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(90, 55, 35)
		local cR = item.colors[2] or Color3.fromRGB(130, 30, 50)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(target))
		local L = 3
		S.hold(me, 2.7)
		S.say(me.model, "GIOCO DELLE SEDIE!", cR, 0.9)
		S.show("glyphs", P + UP * 5, { tx = "♪♫", c = GHOST, n = 8, mode = "spin", dur = 1.8 })
		local chairs = {}
		for i = 1, 2 do
			local ok, ch = pcall(S.prop, "chair", "chair", { GHOST, cW, GHOST }, 3)
			if not ok or not ch then
				ch = S.part({ size = Vector3.new(2, 3, 2), color = GHOST })
			end
			ghostify(ch)
			S.remove(ch, L)
			chairs[i] = ch
		end
		local st = { dive = 0, from = {} }
		S.fx("spawn", { c = GHOST, pos = P, r = 5 })
		S.loop(function(dt, t)
			if not S.alive(rec) then
				return false
			end
			for i = 1, 2 do
				local ch = chairs[i]
				if ch.Parent then
					local a = t * 3.2 + i * math.pi
					local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5
					local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
					local hop = math.abs(math.sin(t * 9)) * 0.9
					local pos = ring + UP * (1.5 + hop)
					if st.dive > 0 then
						st.from[i] = st.from[i] or pos
						pos = st.from[i]:Lerp(P + UP * 1.6, st.dive) + UP * math.sin(st.dive * math.pi) * 3
						tang = G.flatDir(st.from[i], P)
					end
					S.place(ch, S.face(pos, tang) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.15))
				end
			end
			return st.dive < 1 or t < 2.6
		end, L)
		G.after(1.15, function()
			if S.alive(rec) then
				S.warn(P, 3.5, 0.95, c)
			end
		end, "sedie avviso")
		G.after(1.75, function()
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			S.say(me.model, "STOP!", cR, 0.6)
			S.show("label", P + UP * 6, { tx = "STOP!", c = cR, size = 1.2 })
			S.anim(0.35, function(a)
				st.dive = math.max(0.01, a)
			end)
		end, "sedie stop")
		G.after(2.1, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 7, { tx = "SEDUTO!", c = GHOST, size = 1.3 })
			S.fx("thud", { pos = P, r = 3.5 })
			S.shake(P, 0.6)
			S.hit(u, P, 3.5, 7 * k, { knock = 10, up = 14, stun = 0.4, fx = item.fx, bag = rec })
			if me.alive and me.model then
				S.say(me.model, "HO VINTO IO!", cR, 0.8)
			end
			for i = 1, 2 do
				if chairs[i].Parent then
					S.fx("poof", { c = GHOST, pos = P + UP * 1.5, r = 2 })
					S.fade(chairs[i], 0.4)
				end
			end
		end, "sedie seduto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.7,
				next = G.now() + 0.4,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
