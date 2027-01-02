-- ADMIN (stella C): uno scherzo da "pannello admin" finto (nessun potere vero, solo scena).
-- Dal cielo scende una console nera sopra di te che si accende ("> login admin..."). Scrive due comandi:
--  "/lag": il nemico sfarfalla di quadratini (cerchio d'avviso), poi resta rallentato con una botta.
--  "/ban": un martellone rosso e oro cala dal cielo seguendo il nemico, si ferma (cerchio grande) e si abbatte a
--  ventaglio e piovono le lettere di "BANNATO". Alla fine la console scrive "scherzavo :)" e si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CODE = Color3.fromRGB(90, 255, 120)
	local RED = Color3.fromRGB(255, 60, 60)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local cHead = item.colors[1] or RED
		local cHandle = item.colors[2] or Color3.fromRGB(255, 200, 60)
		local fxc = G.fxColor(item.fx, RED)
		local side = Vector3.new(-dir.Z, 0, dir.X)

		-- la console finta che scende dal cielo
		local function consolePos()
			return G.pos(u) + UP * 6 - dir * 1.5
		end
		local panel = S.part({ size = Vector3.new(5, 3, 0.3), color = Color3.fromRGB(15, 18, 22), mat = "Metal", life = 8 })
		local glow = S.part({ size = Vector3.new(4.4, 2.4, 0.1), color = CODE, neon = true, transp = 0.6, life = 8 })
		rec.panel = panel
		rec.glow = glow
		local t0 = G.now()
		S.loop(function()
			if not (S.alive(rec) and panel.Parent and u.alive) then
				return false
			end
			local drop = math.max(0, 1 - (G.now() - t0) / 0.6) * 30
			local p = consolePos() + UP * drop
			panel.CFrame = S.face(p, dir)
			glow.CFrame = S.face(p, dir) * CFrame.new(0, 0, -0.2)
			return true
		end, 7)
		S.show("spot", G.pos(u), { c = CODE, dur = 0.8 })
		local function type_(text, col)
			if panel.Parent then
				S.say(panel, text, col or CODE, 1.2)
			end
		end
		type_("> login admin...")
		S.seq({
			{ 0.6, function()
				type_("ACCESSO OK (FINTO)")
				S.show("screen", panel, { tx = "SUDO_PANNELLO_ADMIN_BAN_LAG_KICK", c = CODE, dur = 5 })
			end },
			-- /lag
			{ 1.1, function()
				local t = S.enemy(u, 60)
				if not (S.alive(rec) and u.alive and t) then
					return
				end
				type_("> /lag")
				local tp = S.ground(G.pos(t))
				S.warn(tp, 4, 0.6, CODE)
				S.show("glitch", t, { c = CODE, dur = 0.8 })
				S.seq({
					{ 0.6, function()
						if S.alive(rec) and u.alive then
							S.hit(u, tp, 4, 5 * k, { slow = 2.5, bag = rec })
							S.show("label", tp + UP * 5, { tx = "LAG!", c = CODE })
						end
					end },
				})
			end },
			-- /ban: il martellone
			{ 2.3, function()
				local t = S.enemy(u, 60)
				if not (S.alive(rec) and u.alive) then
					return
				end
				type_("> /ban", RED)
				local L = 9 * size
				local R = 6 * size
				local tp, d, sd, pivot
				local function aimAt()
					if t and t.alive then
						tp = S.ground(G.pos(t))
					elseif not tp then
						tp = S.ground(G.pos(u) + dir * 14)
					end
					d = G.flatDir(G.pos(u), tp)
					if d.Magnitude < 0.1 then
						d = dir
					end
					sd = Vector3.new(-d.Z, 0, d.X)
					pivot = tp - d * L + UP * 1.5
				end
				aimAt()
				local handle = S.part({ size = Vector3.new(0.9, L, 0.9), color = cHandle, mat = "Wood", life = 3.5 })
				local head = S.part({ size = Vector3.new(3.2, 3.2, 6) * size, color = cHead, mat = "Metal", life = 3.5 })
				local band = S.part({ size = Vector3.new(3.4, 3.4, 1) * size, color = cHandle, neon = true, life = 3.5 })
				local function placeAt(p, th)
					local axis = UP * math.cos(th) + d * math.sin(th)
					local zz = sd:Cross(axis)
					handle.CFrame = CFrame.fromMatrix(p + axis * (L / 2), sd, axis, zz)
					head.CFrame = CFrame.fromMatrix(p + axis * L, sd, axis, zz)
					band.CFrame = head.CFrame
				end
				placeAt(pivot + UP * 40, 0)
				S.say(head, "BAN", RED, 1.6)
				-- cala dal cielo seguendo il nemico (0,6 s); poi si ferma: cerchio (0,6 s) e si abbatte
				S.anim(0.6, function(a)
					if head.Parent then
						aimAt()
						placeAt(pivot + UP * 40 * (1 - S.ease.out(a)), 0)
					end
				end, function()
					if not (S.alive(rec) and u.alive and head.Parent) then
						return
					end
					S.warn(tp, R, 0.6, RED)
					S.warn(S.ground((pivot + tp) / 2), L / 2, 0.6, cHandle)
					S.anim(0.6, function(a)
						if head.Parent then
							local b = math.max(0, (a - 0.25) / 0.75)
							placeAt(pivot, b * b * math.pi / 2)
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local hit = S.hit(u, tp, R, 14 * k, { knock = 70, stun = 1, fx = item.fx, bag = rec })
						if hit == 0 then
							S.line(u, pivot, tp, 1.5, 8 * k, { knock = 50, fx = item.fx, bag = rec })
						end
						S.fx("crater", { pos = tp, r = R })
						S.fx("blast", { pos = tp + UP, r = R, c = fxc })
						S.shake(tp, 2)
						S.show("glyphs", tp + UP * 10, { tx = "BANNATO", mode = "rain", r = R + 2, n = 28, c = RED, c2 = cHandle, dur = 2 })
						S.show("label", tp + UP * 6, { tx = "BANNATO!", c = RED })
						S.fade(head, 1)
						S.fade(handle, 1)
						S.fade(band, 1)
					end)
				end)
			end },
			{ 4.4, function()
				type_("...scherzavo :)", Color3.new(1, 1, 1))
			end },
			{ 5.6, function()
				type_("> logout", CODE)
				if panel.Parent then
					S.fx("poof", { pos = panel.Position, r = 3, c = CODE })
					S.fade(panel, 0.5)
					S.fade(glow, 0.5)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			S.say(u.model, "SONO L'ADMIN!", RED, 1)
			run(rec, dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.panel and rec.panel.Parent then
				S.remove(rec.panel)
			end
			if rec.glow and rec.glow.Parent then
				S.remove(rec.glow)
			end
		end,
	}
end
